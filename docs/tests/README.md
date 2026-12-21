# Test Documentation

Document all tests and outcomes here.

## Structure

- `docs/tests/README.md`: Overview and current baseline status
- `docs/tests/criteria.md`: Metric definitions, interpretation logic, and Phase 0 thresholds
- `docs/tests/phase-0/baseline.csv`: Phase 0 baseline run metrics (CSV)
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
- **Environment:** Single OpenCode CLI (`C:\Users\FCO\.opencode\bin\opencode.exe`, **`v2.6.6`**). Note: the background service (`PID 7236`, `http://127.0.0.1:28894`) was still running **`v2.5.1`** in memory during the T01 check; restart it to pick up `v2.6.6`.
- **Setup completed:**
  - `sandbox/` TypeScript project (`P0-T3`) with 3 layers (`handler` → `logic` → `db`), 4 modules (`auth`, `catalog`, `orders`, `billing`), `shared/`, `migrations/001_init.sql`, `config/external.json`, `.env.example`, `npm test` (9/9 passing), and `npm run typecheck` (0 errors).
  - `sandbox/.forge/` draft docs (`P0-T4`): `AGENTS.md`, `ARCHITECTURE.md`, `conventions.md`, 2 skills, and draft `gate.yaml`.
  - Reworked `tasks/T01.md`–`T12.md` (`P0-T5`) and created `tasks/expected.json` (`P0-T6`).
  - Reworked `tests/harness.sh` (`P0-T7`): resets only `sandbox/`, closes stdin (`< /dev/null`) to prevent `opencode run` from blocking on EOF, saves per-task artifacts, extracts token counts from JSON events, and appends valid CSV rows to `baseline.csv`.
- **First test check (T01 only — T02–T12 not run):** **PASS**
  - Result row: `T01,0,0,36127,0,0,0,"opencode_exit=0 | test_exit=0 | typecheck_exit=0 | tokens(in=34873,out=1254,reasoning=487) | changed=[src/shared/logger.ts]"`
  - Changed file: `src/shared/logger.ts` only (0 out-of-scope edits; `if (level == null) return "INFO";`).
  - Verified directly: `getLevelName(null) === "INFO"`, `getLevelName(undefined) === "INFO"`, `getLevelName("info") === "INFO"`.
  - Verification: `npm test` passed (9/9), `npm run typecheck` exited 0.
  - Duration: 59s. Artifacts saved in `docs/tests/phase-0/runs/T01/`.
  - Note: `sandbox/` was restored to its clean committed baseline after recording T01 so future baseline runs start fresh.
  - Note: Harness hang finding — `opencode run` blocks indefinitely when piped `stdin` is left open; redirecting `< /dev/null` resolves it. Also `opencode run --standalone` hung during initial diagnostics (`serve --stdio --port 0`), so the harness runs against the active background service by default.
