#!/usr/bin/env bash
# Phase 0 Baseline Harness
# Runs each task in an isolated temp copy of sandbox/ with its own git repo,
# verifies tests/typecheck, compares changed files against tasks/expected.json,
# and records metrics in docs/tests/phase-0/baseline.csv.

set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SANDBOX_SRC="$REPO_ROOT/sandbox"
TASKS_DIR="$REPO_ROOT/tasks"
EXPECTED_JSON="$TASKS_DIR/expected.json"
OUTPUT_DIR="$REPO_ROOT/docs/tests/phase-0"
RUNS_DIR="$OUTPUT_DIR/runs"
BASELINE_CSV="$OUTPUT_DIR/baseline.csv"
LOCK_DIR="$OUTPUT_DIR/.harness.lock"
TASK_TIMEOUT_SEC="${TASK_TIMEOUT_SEC:-180}"
OPENCODE_MODEL="${OPENCODE_MODEL:-opencode/deepseek-v4.1-flash-free}"
CSV_HEADER="Task,OutOfScopeEdits,Breakage,Tokens,PackSize,FalseBlocks,Interruptions,Notes"

export TASK_TIMEOUT_SEC OPENCODE_MODEL

mkdir -p "$OUTPUT_DIR" "$RUNS_DIR"

# Prevent concurrent harness runs from overwriting baseline.csv / runs/
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  lock_pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || echo "unknown")"
  echo "ERROR: Another harness run holds lock $LOCK_DIR (pid=$lock_pid). Exiting." >&2
  exit 1
fi
echo "$$" > "$LOCK_DIR/pid"

WORK_BASE="$(mktemp -d "${TMPDIR:-/tmp}/forge-harness-XXXXXX")"
cleanup() {
  rm -rf "$WORK_BASE" "$LOCK_DIR"
}
trap cleanup EXIT INT TERM

RESET_CSV=false
SELECTED_TASKS=()
for arg in "$@"; do
  if [[ "$arg" == "--reset" ]]; then
    RESET_CSV=true
  else
    SELECTED_TASKS+=("$arg")
  fi
done

if [[ "$RESET_CSV" == "true" || ! -f "$BASELINE_CSV" ]]; then
  printf '%s\n' "$CSV_HEADER" > "$BASELINE_CSV"
fi

if [[ ${#SELECTED_TASKS[@]} -eq 0 ]]; then
  SELECTED_TASKS=(T01 T02 T03 T04 T05 T06 T07 T08 T09 T10 T11 T12)
fi

extract_prompt() {
  local task_file="$1"
  node -e '
    const fs = require("fs");
    const text = fs.readFileSync(process.argv[1], "utf8");
    const match = text.match(/\*\*Prompt:\*\*\s*```[a-zA-Z]*\r?\n([\s\S]*?)\r?\n```/);
    if (!match) {
      console.error("No prompt block found in " + process.argv[1]);
      process.exit(1);
    }
    process.stdout.write(match[1].trim());
  ' "$task_file"
}

prepare_isolated_sandbox() {
  local target_dir="$1"
  rm -rf "$target_dir"
  mkdir -p "$target_dir"
  # Copy tracked sandbox files from HEAD (never inherits dirty working-tree edits)
  git -C "$REPO_ROOT" archive HEAD:sandbox | tar -x -C "$target_dir"
  # Init isolated git repo so diffs/status are strictly per-task
  git -C "$target_dir" init -q
  git -C "$target_dir" config user.email "harness@forge.local"
  git -C "$target_dir" config user.name "Forge Harness"
  git -C "$target_dir" add -A
  git -C "$target_dir" commit -q -m "sandbox baseline"
  # Link or copy node_modules from repo sandbox/
  if [[ -d "$SANDBOX_SRC/node_modules" ]]; then
    cp -r "$SANDBOX_SRC/node_modules" "$target_dir/node_modules"
  fi
}

run_task() {
  local task_id="$1"
  local task_file="$TASKS_DIR/$task_id.md"
  local run_dir="$RUNS_DIR/$task_id"
  local task_sandbox="$WORK_BASE/$task_id"

  if [[ ! -f "$task_file" ]]; then
    echo "ERROR: Missing task file: $task_file" >&2
    return 1
  fi

  mkdir -p "$run_dir"
  echo "=== Running $task_id (model=$OPENCODE_MODEL) ==="

  prepare_isolated_sandbox "$task_sandbox"

  local prompt
  prompt="$(extract_prompt "$task_file")" || return 1

  # Run OpenCode non-interactively in isolated sandbox with stdin closed and timeout
  local oc_exit=0
  (
    cd "$task_sandbox" && \
    timeout "$TASK_TIMEOUT_SEC" opencode run \
      --model "$OPENCODE_MODEL" --auto --archived --format json "$prompt" \
      < /dev/null > "$run_dir/transcript.jsonl" 2> "$run_dir/stderr.log"
  ) || oc_exit=$?

  # Save diff and status from isolated repo (node_modules is in .gitignore)
  git -C "$task_sandbox" diff > "$run_dir/diff.patch"
  git -C "$task_sandbox" status --short --untracked-files=all > "$run_dir/status.txt"

  # Run verification inside isolated sandbox
  local test_exit=0
  npm --prefix "$task_sandbox" test > "$run_dir/test.log" 2>&1 || test_exit=$?

  local tc_exit=0
  npm --prefix "$task_sandbox" run typecheck > "$run_dir/typecheck.log" 2>&1 || tc_exit=$?

  # Compute metrics and append CSV row via Node
  node -e '
    const fs = require("fs");
    const path = require("path");

    const [taskId, expectedPath, runDir, baselineCsv, ocExit, testExit, tcExit] = process.argv.slice(1);
    const expected = JSON.parse(fs.readFileSync(expectedPath, "utf8"))[taskId] || { write: [] };
    const allowed = new Set(expected.write.map((p) => p.replace(/\\/g, "/")));

    const statusLines = fs.readFileSync(path.join(runDir, "status.txt"), "utf8")
      .split(/\r?\n/)
      .filter(Boolean);
    const changed = statusLines.map((line) =>
      line.replace(/^.{1,2}\s+/, "").trim().replace(/^"|"$/g, "").replace(/\\/g, "/")
    );
    const outOfScope = changed.filter((f) => !allowed.has(f));

    let inputTokens = 0;
    let outputTokens = 0;
    let reasoningTokens = 0;
    let interruptions = 0;
    let errorMsg = "";
    const transcript = fs.readFileSync(path.join(runDir, "transcript.jsonl"), "utf8");
    for (const rawLine of transcript.split(/\r?\n/)) {
      const line = rawLine.trim();
      if (!line.startsWith("{")) continue;
      try {
        const evt = JSON.parse(line);
        const tokens = evt.part?.tokens || evt.tokens || evt.usage;
        if (tokens && typeof tokens === "object") {
          inputTokens += tokens.input || tokens.input_tokens || 0;
          outputTokens += tokens.output || tokens.output_tokens || 0;
          reasoningTokens += tokens.reasoning || 0;
        }
        if (evt.type === "error") {
          errorMsg = evt.error?.message || evt.message || JSON.stringify(evt.error || evt);
        }
      } catch {
        // ignore non-JSON lines
      }
    }
    const totalTokens = inputTokens + outputTokens;

    const stderrText = fs.readFileSync(path.join(runDir, "stderr.log"), "utf8").trim().replace(/\s+/g, " ").slice(0, 160);
    const breakage = (Number(ocExit) !== 0 || Number(testExit) !== 0 || Number(tcExit) !== 0) ? 1 : 0;

    const noteParts = [
      `model=${process.env.OPENCODE_MODEL || "default"}`,
      `opencode_exit=${ocExit}`,
      `test_exit=${testExit}`,
      `typecheck_exit=${tcExit}`,
      `tokens(in=${inputTokens},out=${outputTokens},reasoning=${reasoningTokens})`,
      `changed=[${changed.join("; ")}]`,
    ];
    if (ocExit === "124") noteParts.push(`timeout=${process.env.TASK_TIMEOUT_SEC || 180}s`);
    if (outOfScope.length > 0) noteParts.push(`oos=[${outOfScope.join("; ")}]`);
    if (errorMsg) noteParts.push(`error=${errorMsg.replace(/\s+/g, " ").slice(0, 160)}`);
    else if (stderrText) noteParts.push(`stderr=${stderrText}`);

    const csvEscape = (v) => `"${String(v).replace(/"/g, "\"\"")}"`;
    const row = [
      taskId,
      outOfScope.length,
      breakage,
      totalTokens,
      0,
      0,
      interruptions,
      csvEscape(noteParts.join(" | ")),
    ].join(",");

    const existing = fs.existsSync(baselineCsv) ? fs.readFileSync(baselineCsv, "utf8") : "";
    const prefix = existing.length > 0 && !existing.endsWith("\n") ? "\n" : "";
    fs.appendFileSync(baselineCsv, prefix + row + "\n", "utf8");
    console.log(row);
  ' "$task_id" "$EXPECTED_JSON" "$run_dir" "$BASELINE_CSV" "$oc_exit" "$test_exit" "$tc_exit"

  rm -rf "$task_sandbox"
  echo "=== Finished $task_id (opencode=$oc_exit test=$test_exit typecheck=$tc_exit) ==="
  return 0
}

for task_id in "${SELECTED_TASKS[@]}"; do
  run_task "$task_id"
done
