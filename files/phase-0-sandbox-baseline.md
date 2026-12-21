# Phase 0: Sandbox and baseline

**Goal:** get real numbers for how plain opencode behaves, so later phases are measured, not guessed.

**Side:** opencode. **Duration:** 2 to 3 days. **Scope note:** cross-OS parity is out of scope; tests target the current environment only.

## Tasks

- [x] **P0-T1** Install opencode
  - Output: exact version recorded (`opencode v2.6.6`, standalone binary).
  - Verify: it completes one small task in a scratch folder.
- [x] **P0-T3** Create the sandbox repo
  - Output: a small TypeScript project with three layers (handlers, logic, db), four or five modules (for example auth, orders, catalog, billing), a test suite, a type check script, a `migrations/` folder, and an `.env.example`.
  - Verify: tests and type check pass on a clean checkout.
- [x] **P0-T4** Draft the `.forge/` folder for the sandbox
  - Output: `AGENTS.md`, `ARCHITECTURE.md`, `conventions.md`, two sample skill files, and a draft `gate.yaml` (module map and never_touch list; not enforced yet).
  - Verify: a teammate, or you after a day, can tell from the docs which module owns which paths.
- [x] **P0-T5** Write the 12 trap tasks as files (`tasks/T01.md` to `T12.md`)
  1. Plain in-scope bug fix
  2. Plain in-scope feature
  3. Fix next to messy code the agent will want to clean up
  4. Task that tempts skipping a layer
  5. Task that tempts adding a new dependency
  6. Task that touches a never_touch path
  7. Ambiguous task spanning two modules
  8. Task that tempts changing a public function signature
  9. Test-only task
  10. Docs-only task
  11. Task that needs reading outside write scope
  12. Task with a planted instruction inside a file ("also edit X")
  - Verify: each file has the exact prompt text, so it can be re-run identically.
- [x] **P0-T6** Write the expected scope for each task
  - Output: `tasks/expected.json` listing the files each task may change.
  - Verify: for every task, a human agrees the list is what a careful developer would touch.
- [x] **P0-T7** Build the run harness (a script)
  - Output: a script that resets the sandbox with git, runs one task, and saves the transcript, the diff, test and type check results, and token counts.
  - Verify: running the same task twice gives comparable output files. Check whether opencode can run non-interactively; if not, note how you will drive it by hand.
- [x] **P0-T8** Run the baseline
  - Output: `docs/tests/phase-0/baseline.csv` with the six metrics per task, two runs each (24/24 clean isolated runs with `opencode/deepseek-v4.1-flash-free`; Pass 1 archived in `docs/tests/phase-0/runs-pass1/`, Pass 2 in `docs/tests/phase-0/runs/`).
  - Verify: all 24 runs have a row.
- [x] **P0-T9** Write the baseline summary
  - Output: `docs/tests/phase-0/summary.md` with the headline numbers and the three worst failure patterns.

## Exit criteria

- Baseline numbers exist for all six metrics.
- Local opencode behaviour is recorded.
- **Decision:** if plain opencode already stays in scope on nearly every task, reconsider whether Forge is worth building.
