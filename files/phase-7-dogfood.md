# Phase 7: Dogfood

**Goal:** prove the gate is usable on real work, not just on test tasks. This is the go or no-go for building the UI.

**Side:** opencode. **Duration:** 2 weeks, alongside other work.

## Tasks

- [ ] **P7-T1** Choose the real project
  - Output: a real codebase (ideally Forge's own) with its `.forge/` folder written.
- [ ] **P7-T2** Turn on logging for everything
  - Output: every block, ask, approval, and recommendation is in the audit log.
- [ ] **P7-T3** Metrics script
  - Output: a script that reads the logs and prints the six metrics for a given week.
- [ ] **P7-T4** Work normally for two weeks
  - Rule: use the gated setup for all agent work in the project. Note each time you were tempted to bypass it, and why.
- [ ] **P7-T5** Weekly review (twice)
  - Output: a short note each week covering false blocks, interruptions per task, tokens against baseline, and how many recommendations you adopted.
- [ ] **P7-T6** Tune from the evidence
  - Output: changes to `gate.yaml` and the docs based on the denials. If you keep widening the same path, fix the module map.
- [ ] **P7-T7** Write the go or no-go note
  - Output: one page answering: would I turn the gate off? Is token use no worse than baseline? What did I need that only a UI would give?
- [ ] **P7-T8** Choose the UI shape
  - Output: a decision between a VS Code extension panel (cheapest, cross-platform for free) or a standalone app, based on what you actually needed.

## Exit criteria

- False blocks are rare enough that you do not want to turn the gate off.
- Tokens per task are no worse than baseline.
- The UI shape is chosen and written down.
