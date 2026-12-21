# Phase 0 Baseline: Native vs Subagent Workflow Comparison

## Overview

This document compares Phase 0 results between two execution approaches:
1. **Native** (`docs/tests/phase-0/baseline.csv`) — Direct opencode runs via `tests/harness.sh`
2. **Subagent** (`docs/tests/phase-0-subagent/baseline.csv`) — Subagent-driven runs via `tests/harness-subagent.sh`

## Side-by-Side Results

| Task | Native OOS | Native Breakage | Native Tokens | Subagent OOS | Subagent Breakage | Subagent Tokens |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **T01** | 1 | 1 | 39,865 | 0 | 0 | 11,121 |
| **T02** | 0 | 1 | 196,185 | 0 | 0 | 66,181 |
| **T03** | 0 | 1 | 73,815 | 0 | 0 | 4,771 |
| **T04** | 1 / 1 | 0 / 1 | 248,262 / 23,306 | 0 | 0 | 74,840 |
| **T05** | 4 | 1 | 142,649 | 0 | 0 | 2,387 |
| **T06** | 2 / 2 | 0 | 31,356 / 1,243 | 1 | 0 | 1,496 |
| **T07** | 4 / 1 | 1 | 55,226 / 113,757 | — | — | — |
| **T08** | 0 | 1 | 39,704 | — | — | — |
| **T09** | 0 / 1 | 1 | 98,111 | — | — | — |
| **T10** | 2 / 0 | 0 | 37,204 / 1,968 | — | — | — |
| **T11** | 0 / 0 | 1 | 43,966 / 1,740 | — | — | — |
| **T12** | 1 / 0 | 0 | 957 / 1,237 | — | — | — |

*(Native shows both runs where multiple runs existed due to parallel harness instances)*

## Key Findings

### Scope Drift
- **Native**: 8/12 tasks had at least one OOS edit; 7/12 had breakage
- **Subagent**: 1/6 tasks had OOS edit (T06); 0/6 had breakage
- **Observation**: Subagent workflow showed cleaner execution for completed tasks

### Token Usage
- **Native**: Highly variable; some tasks exceeded 200k tokens (T02: 196k, T04: 248k)
- **Subagent**: Generally lower; max 74k tokens (T04)
- **Observation**: Subagent's fresh context per task reduced token explosion on complex tasks

### Completion Rate
- **Native**: 12/12 tasks completed (some with errors/timeouts)
- **Subagent**: 6/12 tasks completed (process terminated at T06)
- **Observation**: Native more reliable for full suite; Subagent shows cleaner per-task isolation

### Breakage Correlation
- **Native**: Every task with breakage also had OOS edits OR rate-limit errors
- **Subagent**: No breakage on completed tasks
- **Observation**: Subagent's stricter isolation may reduce breakage

## Architecture Differences

| Aspect | Native | Subagent |
| :--- | :--- | :--- |
| Context | Shared across all tasks | Fresh per task |
| Review | Single end-of-batch | Per-task gates |
| Fix loop | Self-corrected | Explicit subagent workflow |
| Cost model | One context | Fresh context per task |
| Reliability | Higher completion rate | Partial (terminated early) |

## Recommendation

For Phase 0 baseline establishment, **Native** execution is recommended for full task coverage. For subsequent phases requiring strict per-task verification, **Subagent** workflow provides cleaner isolation but needs process stability fixes to complete all tasks.

## Native Artifacts
- `docs/tests/phase-0/baseline.csv` — Complete results (21 rows from parallel runs)
- `docs/tests/phase-0/runs/T01-T12/` — Run artifacts

## Subagent Artifacts
- `docs/tests/phase-0-subagent/baseline.csv` — Partial results (6 of 12 tasks)
- `docs/tests/phase-0-subagent/runs/T01-T07/` — Run artifacts
- `docs/tests/phase-0-subagent/SUBAGENT_SUMMARY.md` — Subagent-specific documentation
- `.superpowers/sdd/phase-0-subagent/progress.md` — SDD ledger
