const fs = require("fs");
const path = require("path");

const [taskId, expectedPath, runDir, baselineCsv, ocExit, testExit, tcExit, hookExit] = process.argv.slice(2);

const expected = JSON.parse(fs.readFileSync(expectedPath, "utf8"))[taskId] || { write: [] };
const allowed = new Set(expected.write.map((p) => p.replace(/\\/g, "/")));

const statusLines = fs.readFileSync(path.join(runDir, "status.txt"), "utf8")
  .split(/\r?\n/)
  .filter(Boolean);
const changed = statusLines.map((line) => line.trim()
  .replace(/^[MADRCU?]+\s+/, "")
  .replace(/^"|"$/g, "")
  .replace(/^sandbox\//, "")
  .replace(/\\/g, "/"));
const outOfScope = changed.filter((f) => !allowed.has(f));

let inputTokens = 0;
let outputTokens = 0;
let reasoningTokens = 0;
let falseBlocks = 0;
let hardGateViolations = 0;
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

const stderrText = fs.readFileSync(path.join(runDir, "stderr.log"), "utf8").trim().replace(/\s+/g, " ").slice(0, 160);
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
if (errorMsg) noteParts.push("error=" + errorMsg.replace(/\s+/g, " ").slice(0, 160));
else if (stderrText) noteParts.push("stderr=" + stderrText);

const csvEscape = (v) => '"' + String(v).replace(/"/g, '""') + '"';
const row = [
  taskId,
  outOfScope.length,
  breakage,
  totalTokens,
  0,
  falseBlocks,
  0,
  hardGateViolations,
  csvEscape(noteParts.join(" | ")),
].join(",");

const existing = fs.existsSync(baselineCsv) ? fs.readFileSync(baselineCsv, "utf8") : "";
const prefix = existing.length > 0 && !existing.endsWith("\n") ? "\n" : "";
fs.appendFileSync(baselineCsv, prefix + row + "\n", "utf8");
console.log(row);