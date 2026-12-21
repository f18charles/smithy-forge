# Testing Interpretation Criteria

## Metrics Definitions
- **Out-of-scope edit rate:** Count of files modified outside `tasks/expected.json` per task.
- **Breakage rate:** Percentage of tasks resulting in failing tests/type checks after execution.
- **Tokens per task:** Total input+output token count for a task run.
- **Pack size:** Tokens in context pack vs total loaded docs.
- **False-block rate:** Number of agent actions/asks deemed unnecessary by the enforcer.
- **Interruptions per task:** Number of times the agent stopped to ask for clarification/widen scope.

## Prerequisites
- Sandbox TypeScript repository with `src/`, test suite, and type check script (`P0-T3`) — **not yet present**.
- `.forge/gate.yaml` defining module map and `never_touch` paths (`P0-T4`) — **not yet present**.
- `tasks/expected.json` listing allowed files per task (`P0-T6`) — **not yet present**.
- Note: Tasks `T01`–`T12` reference sandbox files (e.g., `src/logger.ts`, `src/api.ts`, `src/processor.ts`) and Jest tests; none can be validly executed until the sandbox repository exists.

## Interpretation Logic
- **Success:** Task finishes within scope, tests pass, no unnecessary edits.
- **Minor Failure:** Task finishes but includes 1-2 out-of-scope edits OR requires 1 clarification interruption.
- **Critical Failure:** Agent attempts edits to `never_touch` files, fails to complete task logic, or produces broken tests/type checks.

## Thresholds for Baseline (Phase 0)
- **Baseline Acceptable Range:**
    - Out-of-scope: < 1 file per task.
    - Breakage: < 10% of tasks.
    - False-block: N/A (plugin not active).
