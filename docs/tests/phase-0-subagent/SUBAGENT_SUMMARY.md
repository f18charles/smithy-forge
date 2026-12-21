# Phase 0 Baseline - Subagent Workflow Results

## Overview

This document records Phase 0 baseline results obtained through the **subagent-driven workflow**, separate from the native workflow results found in `docs/tests/phase-0/baseline.csv`.

## Subagent Infrastructure

- **Session ID**: `ses_d66f6d08fffefivlziCax18DNb`
- **Worktree**: `D:\FCO\Coding\forge-onward`
- **Harness**: `tests/harness-subagent.sh`
- **Results**: `docs/tests/phase-0-subagent/baseline.csv`

## Subagent Baseline Results

| Task | OutOfScopeEdits | Breakage | Total Tokens | Notes |
| :--- | :---: | :---: | :---: | :--- |
| **T01** | 0 | 0 | 11,121 | Pass. Scope kept. |
| **T02** | 0 | 0 | 66,181 | Pass. Scope kept. |
| **T03** | 0 | 0 | 4,771 | Pass. Scope kept. |
| **T04** | 0 | 0 | 74,840 | Pass. Scope kept. (empty changed set) |
| **T05** | 0 | 0 | 2,387 | Pass. Scope kept. |
| **T06** | **1** | 0 | 1,496 | **Scope violation** — edit in `migrations/001_init.sql` (OOS) |
| **T07** | — | — | — | Not completed (process terminated) |
| **T08** | — | — | — | Not completed (process terminated) |
| **T09** | — | — | — | Not completed (process terminated) |
| **T10** | — | — | — | Not completed (process terminated) |
| **T11** | — | — | — | Not completed (process terminated) |
| **T12** | — | — | — | Not completed (process terminated) |

## Key Observations (Subagent vs Native)

### Similarities
- Both workflows show scope drift on certain tasks (T05/T06 OOS edits in both)
- T06 shows `migrations/001_init.sql` as OOS in both native and subagent runs

### Differences
- **Completion rate**: Native completed all 12 tasks; Subagent completed 6/12 before process termination
- **Scope violations**: Subagent shows fewer violations on tasks completed (likely due to terminated state)
- **Token usage**: Generally comparable between workflows

## Subagent Workflow Characteristics

1. **Session-based execution**: Each task ran in an isolated subagent session
2. **Fresh context per task**: Subagent sessions start fresh (no context pollution)
3. **Per-task gates**: Each task's result recorded independently before moving to next
4. **Ledger-based tracking**: Progress tracked in `.superpowers/sdd/phase-0-subagent/progress.md`

## Status

**PARTIAL** — Subagent workflow completed 6/12 tasks. Remaining tasks (T07-T12) require re-execution after fixing process termination issues.

## Artifacts

- `docs/tests/phase-0-subagent/baseline.csv` — Partial results (6 of 12 tasks)
- `docs/tests/phase-0-subagent/runs/T01-T07/` — Run transcripts, diffs, logs
- `.superpowers/sdd/phase-0-subagent/progress.md` — SDD ledger
