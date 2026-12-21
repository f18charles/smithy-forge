# Test Documentation

Document all tests and outcomes here.

## Structure

- `docs/tests/README.md`: Overview and current baseline status
- `docs/tests/criteria.md`: Metric definitions, interpretation logic, and Phase 0 thresholds
- `docs/tests/phase-0/baseline.csv`: Phase 0 baseline run metrics (CSV)

## Metrics to track
- Out-of-scope edit rate
- Breakage rate
- Tokens per task
- Pack size
- False-block rate
- Interruptions per task

## Current Status (2026-12-21)

- **Environment:** Single OpenCode installation verified (`C:\Users\FCO\.opencode\bin\opencode.exe`, **`opencode v2.6.6`**). Previous duplicate npm v1 package (`opencode-ai@1.19.6`) and broken `@opencode/cli` leftovers were removed, resolving the earlier `"V2 permissions are not supported by OpenCode V1"` error. `opencode --standalone models` succeeds.
- **Phase 0 Baseline:** **Blocked at T01 (stopped immediately on first failure; T02–T12 not executed).**
  - **Missing sandbox project (`P0-T3`):** The repository has no `src/` directory, `package.json`, test suite, typecheck script, `migrations/`, or `.env.example`. `T01` asks to fix `src/logger.ts` (`getLevelName`), which does not exist.
  - **Missing prerequisites (`P0-T4`, `P0-T6`):** `.forge/gate.yaml` (with `never_touch`) and `tasks/expected.json` do not exist yet.
  - **Broken harness (`tests/harness.sh`):**
    1. References task filenames like `tasks/T01-plain-bugfix.md`, whereas actual files are `tasks/T01.md`–`tasks/T12.md`.
    2. Calls `npx opencode "$task_file"`, which fails with `npm error 404 Not Found - GET https://registry.npmjs.org/opencode`.
    3. Passes a file path as the directory argument to interactive `opencode` instead of using `opencode run`.
    4. Hardcodes Windows backslash path `REPO_ROOT="D:\FCO\Coding\forge-onward"` inside a bash script.
    5. Runs `git reset --hard HEAD` and `git clean -fd` inside `run_task()`, which wipes uncommitted/untracked files including `docs/tests/phase-0/baseline.csv`.
