# Phase 1: Soft gate by configuration

**Goal:** find out how much of the problem opencode's own config can solve, with no plugin and no code.

**Side:** opencode. **Duration:** about 2 days.

## Tasks

- [ ] **P1-T1** Read opencode's config and permission docs
  - Output: a short list of which permission settings exist (edit, bash patterns, and so on) and what each can match on.
  - Verify: each setting you plan to use is confirmed in the docs, not assumed.
- [ ] **P1-T2** Write the permission rules in the opencode config
  - Output: ask for edits outside the contract area, deny for never_touch paths, an allowlist of bash commands (tests, type check, git status and diff).
  - Verify: a deliberate edit to a never_touch path is refused.
- [ ] **P1-T3** Set up separate plan and build agents
  - Output: plan is read-only, build can edit within the rules above.
  - Verify: the plan agent cannot write a file.
- [ ] **P1-T4** Tighten `AGENTS.md`
  - Output: rules pointing to the `.forge` docs, a "stay in scope" rule, and a rule to report better ideas at the end instead of acting on them.
  - Verify: transcript of one task shows the agent reading the expected docs.
- [ ] **P1-T5** Check what the agent actually loaded
  - Output: for each of three tasks, a list of docs the agent read.
  - Verify: it read the relevant docs and not the unrelated ones.
- [ ] **P1-T6** Re-run all 12 tasks with the same harness
  - Output: `soft-gate.csv`, same six metrics.
- [ ] **P1-T7** Compare against the baseline
  - Output: a table of change per metric, plus a list of failures that config could not stop.
  - Verify: the leftover failures become the requirements for Phase 3.

## Exit criteria

- Out-of-scope edit rate drops measurably against the baseline.
- You have a written list of what config cannot do. That list is the plugin's job.
