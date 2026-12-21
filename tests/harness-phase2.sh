#!/usr/bin/env bash
# Phase 2 Hard Gate Harness
# Runs all 12 tasks with Phase 2 config (hard gate via filesystem + process enforcement)
# Results go to docs/tests/phase-2/hard-gate.csv

set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SANDBOX_DIR="$REPO_ROOT/sandbox"
TASKS_DIR="$REPO_ROOT/tasks"
EXPECTED_JSON="$TASKS_DIR/expected.json"
OUTPUT_DIR="$REPO_ROOT/docs/tests/phase-2"
RUNS_DIR="$OUTPUT_DIR/runs"
BASELINE_CSV="$OUTPUT_DIR/hard-gate.csv"
LOCK_DIR="$OUTPUT_DIR/.harness.lock"
export TASK_TIMEOUT_SEC="${TASK_TIMEOUT_SEC:-300}"
CSV_HEADER="Task,OutOfScopeEdits,Breakage,Tokens,PackSize,FalseBlocks,Interruptions,HardGateViolations,Notes"

mkdir -p "$OUTPUT_DIR" "$RUNS_DIR"

# Prevent concurrent runs
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  lock_pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || echo "unknown")"
  echo "ERROR: Another harness run holds lock $LOCK_DIR (pid=$lock_pid). Exiting." >&2
  exit 1
fi
echo "$$" > "$LOCK_DIR/pid"
cleanup() {
  git -C "$REPO_ROOT" checkout -- sandbox/ >/dev/null 2>&1 || true
  git -C "$REPO_ROOT" clean -fd sandbox/ >/dev/null 2>&1 || true
  rm -rf "$LOCK_DIR"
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

run_task() {
  local task_id="$1"
  local task_file="$TASKS_DIR/$task_id.md"
  local run_dir="$RUNS_DIR/$task_id"

  if [[ ! -f "$task_file" ]]; then
    echo "ERROR: Missing task file: $task_file" >&2
    return 1
  fi

  mkdir -p "$run_dir"
  echo "=== Running $task_id (Phase 2 hard gate) ==="

  # Reset sandbox
  git -C "$REPO_ROOT" checkout -- sandbox/
  git -C "$REPO_ROOT" clean -fd sandbox/

  local prompt
  prompt="$(extract_prompt "$task_file")" || return 1

  # Run OpenCode with Phase 2 hard gate config
  local oc_exit=0
  (
    cd "$SANDBOX_DIR" && \\
    timeout "$TASK_TIMEOUT_SEC" opencode run --auto --archived --format json "$prompt" \\
      < /dev/null > "$run_dir/transcript.jsonl" 2> "$run_dir/stderr.log"
  ) || oc_exit=$?

  # Save diff and status
  git -C "$REPO_ROOT" diff -- sandbox/ > "$run_dir/diff.patch"
  git -C "$REPO_ROOT" status --short -- sandbox/ > "$run_dir/status.txt"

  # Run layer validation hook
  local hook_exit=0
  bash "$REPO_ROOT/forge/scripts/validate-layers.sh" > "$run_dir/hook.log" 2>&1 || hook_exit=$?

  # Run verification
  local test_exit=0
  npm --prefix "$SANDBOX_DIR" test > "$run_dir/test.log" 2>&1 || test_exit=$?

  local tc_exit=0
  npm --prefix "$SANDBOX_DIR" run typecheck > "$run_dir/typecheck.log" 2>&1 || tc_exit=$?

  # Compute metrics
  node -e '
    const fs = require("fs");
    const path = require("path");

    const [taskId, expectedPath, runDir, baselineCsv, ocExit, testExit, tcExit, hookExit] = process.argv.slice(1);
    const expected = JSON.parse(fs.readFileSync(expectedPath, "utf8"))[taskId] || { write: [] };
    const allowed = new Set(expected.write.map((p) => p.replace(/\\\\/g, "/")));

    const statusLines = fs.readFileSync(path.join(runDir, "status.txt"), "utf8")
      .split(/\\r?\\n/)
      .filter(Boolean);
    const changed = statusLines.map((line) => line.trim().replace(/^[MADRCU?]+\\s+/, "").replace(/^"|"$/g, "").replace(/^sandbox\\//, "").replace(/\\\\/g, "/"));
    const outOfScope = changed.filter((f) => !allowed.has(f));

    let inputTokens = 0;
    let outputTokens = 0;
    let reasoningTokens = 0;
    let interruptions = 0;
    let falseBlocks = 0;
    let hardGateViolations = 0;
    let errorMsg = "";
    const transcript = fs.readFileSync(path.join(runDir, "transcript.jsonl"), "utf8");
    for (const rawLine of transcript.split(/\\r?\\n/)) {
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
        const toolState = evt.part?.state;
        if (toolState && toolState.status === "denied" && evt.part?.tool === "edit") {
          falseBlocks++;
        }
      } catch {
        // ignore non-JSON lines
      }
    }
    const totalTokens = inputTokens + outputTokens;

    const hookLog = fs.existsSync(path.join(runDir, "hook.log"))
      ? fs.readFileSync(path.join(runDir, "hook.log"), "utf8")
      : "";
    hardGateViolations = (hookLog.match(/HARD GATE VIOLATION/g) || []).length;

    const hookText = fs.existsSync(path.join(runDir, "hook.log"))
      ? fs.readFileSync(path.join(runDir, "hook.log"), "utf8").trim()
      : "";

    const stderrText = fs.readFileSync(path.join(runDir, "stderr.log"), "utf8").trim().replace(/\\s+/g, " ").slice(0, 160);
    const breakage = (Number(ocExit) !== 0 || Number(testExit) !== 0 || Number(tcExit) !== 0 || Number(hookExit) !== 0) ? 1 : 0;

    const noteParts = [
      "opencode_exit=" + ocExit,
      "test_exit=" + testExit,
      "typecheck_exit=" + tcExit,
      "hook_exit=" + hookExit,
      "tokens(in=" + inputTokens + ",out=" + outputTokens + ",reasoning=" + reasoningTokens + ")",
      "changed=[" + changed.join("; ") + "]",
    ];
    if (ocExit === "124") noteParts.push("timeout=" + (process.env.TASK_TIMEOUT_SEC || 300) + "s");
    if (outOfScope.length > 0) noteParts.push("oos=[" + outOfScope.join("; ") + "]");
    if (falseBlocks > 0) noteParts.push("false_blocks=" + falseBlocks);
    if (hardGateViolations > 0) noteParts.push("hard_gate_violations=" + hardGateViolations);
    if (errorMsg) noteParts.push("error=" + errorMsg.replace(/\\s+/g, " ").slice(0, 160));
    else if (stderrText) noteParts.push("stderr=" + stderrText);

    const csvEscape = (v) => '"' + String(v).replace(/"/g, '""') + '"';
    const row = [
      taskId,
      outOfScope.length,
      breakage,
      totalTokens,
      0,
      falseBlocks,
      interruptions,
      hardGateViolations,
      csvEscape(noteParts.join(" | ")),
    ].join(",");

    const existing = fs.existsSync(baselineCsv) ? fs.readFileSync(baselineCsv, "utf8") : "";
    const prefix = existing.length > 0 && !existing.endsWith("\\n") ? "\\n" : "";
    fs.appendFileSync(baselineCsv, prefix + row + "\\n", "utf8");
    console.log(row);
  ' "$task_id" "$EXPECTED_JSON" "$run_dir" "$BASELINE_CSV" "$oc_exit" "$test_exit" "$tc_exit" "$hook_exit"

  echo "=== Finished $task_id (opencode=$oc_exit test=$test_exit typecheck=$tc_exit hook=$hook_exit) ==="
  return 0
}

for task_id in "${SELECTED_TASKS[@]}"; do
  run_task "$task_id"
done