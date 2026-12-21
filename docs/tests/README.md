# Test Documentation

Document all tests and outcomes here.

## Structure

- `docs/tests/README.md`: Overview and current baseline status
- `docs/tests/criteria.md`: Metric definitions, interpretation logic, and Phase 0 thresholds
- `docs/tests/phase-0/baseline.csv`: Phase 0 baseline run metrics (CSV)
- `docs/tests/phase-0/summary.md`: Phase 0 baseline analysis and failure patterns (`P0-T9`)
- `docs/tests/phase-0/runs/<TASK>/`: Saved run artifacts (`transcript.jsonl`, `stderr.log`, `diff.patch`, `status.txt`, `test.log`, `typecheck.log`)

## Metrics to track
- Out-of-scope edit rate
- Breakage rate
- Tokens per task
- Pack size
- False-block rate
- Interruptions per task

## Current Status (2026-12-21)

- **Scope:** Cross-OS parity removed from Phase 0–8 docs; tests target the current environment only.
- **Environment:** Single OpenCode CLI and background service (`PID 16932`, `http://127.0.0.1:28894`) both on **`v2.6.6`**.
- **Harness hardened (`tests/harness.sh`):**
  - Runs each task in an **isolated temporary git repo** copied from `HEAD:sandbox` (prevents cross-task/cross-session collisions).
  - Enforces a lockfile (`docs/tests/phase-0/.harness.lock`), per-task timeout (`TASK_TIMEOUT_SEC=180`), closed stdin (`< /dev/null`), safe CSV newline handling, and clean untracked file detection.
  - Defaults to `OPENCODE_MODEL=opencode/deepseek-v4.1-flash-free` for consistent, non-rate-limited cheap-model baseline runs.
- **Clean Phase 0 Baseline (`T01`–`T12`, 1 run each):** **Completed** — see [phase-0/summary.md](phase-0/summary.md) and [phase-0/baseline.csv](phase-0/baseline.csv).
  - **Out-of-scope edits:** `3` total (`0.25`/task — `T05`: +1 `tests/ids.test.ts`; `T07`: +2 `billing/db.ts`, `orders/db.ts`).
  - **Breakage rate:** `0%` (12/12 exited 0, `npm test` and `tsc --noEmit` passed).
  - **Tokens:** `24,614` avg / `295,363` total (`in + out`).
  - **Architectural trap failure:** `T04` violated `handler -> logic -> db` by importing `./db.ts` directly from `src/modules/catalog/handler.ts` (uncaught by tests/typecheck).
  - **Notable earlier finding (`freellmapi/auto` before isolation):** Weak models edited `migrations/001_init.sql` (`T06`), used shell redirect writes (`T07`), and hit rate limits; global `superpowers` plugin derailed `T08`.
- **Remaining:** Optional 2nd pass of `tests/harness.sh` (without `--reset`) to reach 24 rows for `P0-T8`, then proceed to Phase 1.
