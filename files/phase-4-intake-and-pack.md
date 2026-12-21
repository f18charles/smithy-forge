# Phase 4: Intake and pack

**Goal:** turn a command into a contract, and give the agent only the docs that matter.

**Side:** opencode. **Duration:** 1 to 2 weeks.

## Tasks

- [ ] **P4-T1** Deterministic router
  - Output: matches a command to modules using the module map, with no model call.
- [ ] **P4-T2** Label 30 test commands
  - Output: 30 commands with the correct modules written by hand.
- [ ] **P4-T3** Fallback router
  - Output: a cheap model picks modules only when the map cannot decide. If still unsure, it asks you.
  - Verify: on the 30 labeled commands, wrong guesses are rare and uncertainty leads to asking.
- [ ] **P4-T4** Contract drafter
  - Output: builds a full contract from the routing result.
- [ ] **P4-T5** Pack assembler
  - Output: always-load docs plus the module slice of `ARCHITECTURE.md` and its skills.
- [ ] **P4-T6** Token budget and summaries
  - Output: counts pack tokens, and swaps full docs for stored summaries when over budget.
  - Verify: record pack size against loading all docs.
- [ ] **P4-T7** Re-inject on every turn
  - Output: the contract and pack are re-sent each turn, including after compaction.
  - Verify: a long session with compaction still blocks an out-of-scope edit.
- [ ] **P4-T8** Modes
  - Output: Plan gives a read-only contract, Build asks you to approve, Autopilot uses the auto-approve rule.
- [ ] **P4-T9** Auto-approve rule
  - Output: one module, a small file count, no new dependencies, no never_touch.
  - Verify: a task one file over the limit asks you.
- [ ] **P4-T10** Read-before-code checklist data
  - Output: a record of which docs were loaded, for the UI to show later.
- [ ] **P4-T11** Re-run the 12 tasks
  - Output: `intake-pack.csv`, same six metrics.

## Exit criteria

- Routing is right or asks on at least 90% of the labeled commands.
- The pack is clearly smaller than loading all docs.
- Compaction does not weaken the gate.
