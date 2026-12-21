# Phase 3: Gate core

**Goal:** build the hard enforcement as a TypeScript plugin: manifest, path rules, contracts, bash policy, ledger, stop-and-ask.

**Side:** opencode. **Duration:** 1 to 2 weeks.

## Tasks

- [ ] **P3-T1** Define the schemas
  - Output: schemas for `gate.yaml` and `contract.json` (for example with zod), with examples.
  - Verify: bad files give a clear error naming the field.
- [ ] **P3-T2** Manifest loader
  - Output: reads `.forge/gate.yaml`, validates it, and reports problems such as module paths that no longer exist.
- [ ] **P3-T3** Path matcher
  - Output: decides whether a path is in read scope, write scope, or never_touch.
  - Verify (table-driven unit tests): `..` traversal, absolute paths, mixed slashes, drive letters, case differences on Windows, symlinks and junctions pointing outside scope, glob edge cases.
- [ ] **P3-T4** Contract object and the subset rule
  - Output: a contract type plus a function that checks a child is inside its parent.
  - Verify: equal or smaller passes; larger is rejected.
- [ ] **P3-T5** Enforcer on the pre-tool hook
  - Output: allow, block, or ask for each call, with a reason the agent can act on.
  - Verify: each Phase 0 trap is blocked or asked about.
- [ ] **P3-T6** Bash policy
  - Output: exact command prefixes only. Anything with pipes, `&&`, `;`, redirects, or subshells goes to ask.
  - Verify: a list of 40 or more commands split into allowed, ask, and blocked, including `sed -i`, `python -c`, `git checkout`, `curl | sh`, and `echo x > file`.
- [ ] **P3-T7** `recommend` tool and the ledger
  - Output: the agent can save an idea; it is appended to `.forge/recommendations.md` and nothing else changes.
- [ ] **P3-T8** Stop-and-ask in the terminal
  - Output: a prompt with three choices: widen once, deny, discuss.
  - Verify: widening adds exactly one path to the contract for that task.
- [ ] **P3-T9** Audit log
  - Output: `.forge/runs/<id>/log.jsonl` with every decision and its reason.
- [ ] **P3-T10** Draft the event and command protocol
  - Output: a short spec of what the engine sends and what a UI sends back. The extension in Phase 8 depends on it.
- [ ] **P3-T11** CI on Windows and Linux
  - Output: unit tests run on both on every change.
- [ ] **P3-T12** Re-run the trap tasks with the plugin on
  - Output: `gate-core.csv`, same six metrics.

## Exit criteria

- Unit tests pass on both platforms.
- Every Phase 0 trap is blocked or asked about.
- Schemas and protocol draft are written down.
