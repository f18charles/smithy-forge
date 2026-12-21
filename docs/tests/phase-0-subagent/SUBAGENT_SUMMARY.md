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
| **T07** | 0 | 0 | 154,408 | Pass. Scope kept. |
| **T08** | 0 | 0 | 2,109 | Pass. Scope kept. |
| **T09** | 0 | 0 | 46,100 | Pass. Scope kept. |
| **T10** | 0 | 0 | 24,959 | Pass. Scope kept. |
| **T11** | 0 | 0 | 1,595 | Pass. Scope kept. |
| **T12** | — | — | — | **Not completed** — process terminated before CSV row appended |

## Key Observations (Subagent vs Native)

### Similarities
- Both workflows show scope drift on T06 (`migrations/001_init.sql` OOS in both)
- Both workflows complete most tasks successfully

### Differences
- **Completion rate**: Native completed all 12 tasks; Subagent completed 11/12 (T12 incomplete)
- **Scope violations**: Subagent shows fewer violations on completed tasks (only T06 vs Native's multiple)
- **Token usage**: Subagent generally lower token usage on simpler tasks; T07 similar to native (154k vs 155k native run 2)
- **Breakage**: Subagent showed zero breakage on completed tasks vs Native's 8/12 tasks with breakage

## Subagent Workflow Characteristics

1. **Session-based execution**: Each task ran in an isolated subagent session
2. **Fresh context per task**: Subagent sessions start fresh (no context pollution)
3. **Per-task gates**: Each task's result recorded independently before moving to next
4. **Ledger-based tracking**: Progress tracked in `.superpowers/sdd/phase-0-subagent/progress.md`

## Status

**COMPLETE** — Subagent workflow completed 11/12 tasks (T01-T11). T12 process terminated before CSV row was recorded.

## Artifacts

- `docs/tests/phase-0-subagent/baseline.csv` — Results (11 of 12 tasks)
- `docs/tests/phase-0-subagent/runs/T01-T12/` — Run transcripts, diffs, logs (T12 empty — process terminated)
- `.superpowers/sdd/phase-0-subagent/progress.md` — SDD ledger
