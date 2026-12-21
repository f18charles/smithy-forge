# Phase 5: Verify and architecture rules

**Goal:** catch what the hooks miss, and enforce your layer rules.

**Side:** opencode. **Duration:** 1 to 2 weeks.

## Tasks

- [ ] **P5-T1** Post-task diff check
  - Output: after the agent says done, compare `git diff` with the contract's write scope.
  - Verify: a file changed through bash, invisible to the hooks, is still flagged.
- [ ] **P5-T2** Flag handling
  - Output: for each out-of-scope file, you choose revert or accept.
- [ ] **P5-T3** Diagnostics loop
  - Output: run the type check and tests, send errors back to the agent, at most 3 rounds.
  - Verify: a failing task stops after 3 rounds instead of spinning.
- [ ] **P5-T4** Layer rule format in `gate.yaml`
  - Output: rules such as "handlers may not import db", with examples.
- [ ] **P5-T5** Layer rule checker
  - Output: import analysis for TypeScript, using the compiler API or an existing dependency tool.
  - Verify: a seeded violation is caught.
- [ ] **P5-T6** Architecture conflict pause
  - Output: the agent pauses and you see the rule, the conflict, and the agent's suggestion, with three choices: approve and update the doc, keep the architecture, or discuss.
- [ ] **P5-T7** Doc update flow
  - Output: approving updates both `ARCHITECTURE.md` and `gate.yaml`.
  - Verify: the next task uses the new rule.
- [ ] **P5-T8** Keep-architecture flow
  - Output: the agent replans inside the rule and the suggestion goes to the ledger.
- [ ] **P5-T9** Review queue data model
  - Output: per-file accept and reject, with the reason passed back to the agent on reject.
- [ ] **P5-T10** End-of-task report
  - Output: done, blocked, and recommendations. Adopt creates a new task with its own contract, Later keeps it, Dismiss closes it.
- [ ] **P5-T11** Re-run the 12 tasks
  - Output: `verify.csv`, same six metrics.

## Exit criteria

- Every seeded violation is caught by a hook or by the diff check.
- The diagnostics loop stops at 3 rounds.
- Approving a conflict changes behaviour on the next task.
