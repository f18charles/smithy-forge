# Phase 9: Fork decision

**Goal:** decide whether a plugin is enough. This phase only runs if Phase 2 or Phase 6 found a gap that a plugin cannot fix. Otherwise, record "no fork needed" and stay on the plugin.

**Side:** opencode. **Duration:** only if triggered.

## Tasks

- [ ] **P9-T1** Collect the gaps
  - Output: a list of everything from `spike-results.md` and `red-team-report.md` that a plugin could not fix, such as subagent calls that cannot be hooked or an agent loop that must change.
- [ ] **P9-T2** Try the cheaper options first
  - Output: for each gap, a note on whether it can be solved by disabling a tool, wrapping a tool, or sending a patch upstream.
- [ ] **P9-T3** Make the decision
  - Output: for each remaining gap, either "accept the risk" with a reason, or "fork" with the exact change needed.
  - Verify: the fork list is as small as possible.

If you decide to fork:

- [ ] **P9-T4** Make the smallest change that closes the gap, on a branch
- [ ] **P9-T5** Open an upstream pull request if the change is generally useful
- [ ] **P9-T6** Set up a routine to rebase on upstream releases, with the Phase 2 matrix and Phase 6 attacks as the regression suite
- [ ] **P9-T7** Pin the version you ship, and record how to update it

## Exit criteria

- A written decision exists: stay on the plugin, or fork with a defined, minimal change.
