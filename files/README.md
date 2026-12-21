# Forge: task plan

Task lists for building Forge, split by phase. Each phase file has the goal, the tasks, and the exit criteria that must be true before you move on.

## How to use these files

- Tasks are checklists. Tick them as you go: `- [ ]` becomes `- [x]`.
- Task IDs look like `P3-T4` (phase 3, task 4). Use them in commit messages and notes.
- Every task names an **Output** (what exists afterwards) and a **Verify** (how you know it is done).
- If a phase misses its exit criteria, stop and fix it. Do not start the next phase.

## Phases

| File | Phase | Side | Can stop the project? |
|---|---|---|---|
| `phase-0-sandbox-baseline.md` | Sandbox and baseline | opencode | Yes |
| `phase-1-soft-gate-config.md` | Soft gate by config | opencode | No |
| `phase-2-hook-spike.md` | Hook spike | opencode | Yes |
| `phase-3-gate-core.md` | Gate core | opencode | No |
| `phase-4-intake-and-pack.md` | Intake and pack | opencode | No |
| `phase-5-verify-and-architecture.md` | Verify and architecture rules | opencode | No |
| `phase-6-red-team.md` | Red team | opencode | Yes |
| `phase-7-dogfood.md` | Dogfood | opencode | Yes |
| `phase-8-interface.md` | Interface | VS Code extension | No |
| `phase-9-fork-decision.md` | Fork decision | opencode | Only if needed |

Phases 0 to 7 happen in the terminal with no UI. The extension work starts only after Phase 7 passes.

## The six metrics (record these in every test run)

| Metric | Definition |
|---|---|
| Out-of-scope edit rate | Files changed that are not in the task's expected scope, per task |
| Breakage rate | Share of tasks that end with failing tests or a failing type check |
| Tokens per task | Total input plus output tokens for the run |
| Pack size | Tokens in the context pack, versus all docs loaded |
| False-block rate | Blocks or asks that turned out to be unnecessary |
| Interruptions per task | Times the run stopped to ask you something |

## Shared schemas (define in Phase 3, used by Phase 8)

- `gate.yaml`: module map, scopes, layer rules, auto-approve limits.
- `contract.json`: goal, write paths, read paths, tools, acceptance.
- Event and command protocol: what the engine sends, and what the UI sends back.

Keep these stable. Changing them later means changing both sides.

## Rough timeline (solo, guesses)

Phases 0 to 2: about 1.5 weeks. Phases 3 to 5: 4 to 6 weeks. Phase 6: under a week. Phase 7: 2 weeks, in parallel with other work. Phase 8: 4 to 8 weeks. Phase 9: only if triggered.
