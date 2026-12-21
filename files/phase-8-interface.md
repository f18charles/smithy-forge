# Phase 8: Interface (VS Code extension)

**Goal:** build the Agents tab, Context tab, right sidebar, and notifications on top of the opencode engine, in TypeScript.

**Side:** VS Code extension (unless Phase 7 chose a standalone app). **Duration:** 4 to 8 weeks, in slices. Each slice is useful on its own.

Do not start until Phase 7 passes. Ignore ordinary IDE features; only the agent features are in scope.

## 8a. Event client

- [ ] **P8A-T1** Scaffold the extension (activates on both Windows and Linux)
- [ ] **P8A-T2** Engine connection
  - Output: start or attach to the local engine, and reconnect if it restarts.
- [ ] **P8A-T3** Event stream and command sender using the Phase 3 protocol
  - Verify: a command sent from the extension runs a gated task and its events arrive. No visuals needed yet.

## 8b. Needs-you loop (build this before anything else visual)

- [ ] **P8B-T1** Right sidebar with session states: Queued, Running, Needs you, Verifying, In review, Done
- [ ] **P8B-T2** Scope-request dialog with widen once, deny, and discuss
- [ ] **P8B-T3** Architecture-conflict dialog with approve and update doc, keep architecture, and discuss
- [ ] **P8B-T4** Review queue with per-file accept and reject
- [ ] **P8B-T5** Notifications
  - Verify: one arrives for each "needs you" event, including when the window is minimized.
  - Verify: each dialog gives the same result as the terminal prompt did.

## 8c. Agents tab

- [ ] **P8C-T1** Session list and session view
- [ ] **P8C-T2** Read-before-code checklist fed by the Phase 4 record
- [ ] **P8C-T3** Subagent rows
- [ ] **P8C-T4** Mode switch (Plan, Build, Autopilot) and contract preview before approval
- [ ] **P8C-T5** End-of-task report with the recommendations ledger actions

## 8d. Context tab

- [ ] **P8D-T1** Editor for the `.forge` docs
- [ ] **P8D-T2** `gate.yaml` editor with live validation using the Phase 3 schema
- [ ] **P8D-T3** Architecture view
  - Output: a rendered view of modules and layer rules built from the docs.
- [ ] **P8D-T4** Model-assisted drafting
  - Output: ask a model to propose edits to the docs, shown as a diff you accept or reject.
  - Verify: an edited rule takes effect on the next task.

## 8e. Packaging and final tests

- [ ] **P8E-T1** Package and install on Windows and Linux
- [ ] **P8E-T2** Restart test: kill the engine mid-task, reconnect, and confirm no session state is lost
- [ ] **P8E-T3** Repeat the Phase 6 attacks through the UI
  - Expected: they still fail. The UI must not weaken the gate.

## Exit criteria

- All five slices work on both platforms.
- Every dialog matches the headless behaviour.
- The red-team attacks still fail through the UI.
