# ADR 001: Hard Gate Architecture

## Status
Accepted

## Context
Phase 1 established a soft gate using declarative permissions (`opencode.jsonc`) and behavioral guidelines (`AGENTS.md`). While effective at reducing scope drift (75% reduction vs Native) and achieving token efficiency, Phase 1 still had breakage issues (33% vs Subagent's 0%) due to timeouts and context explosion.

Phase 2 introduces **hard gates** — runtime enforcement of architectural boundaries that cannot be bypassed by the agent. Hard gates operate at the filesystem and process level to ensure:
1. **Layer isolation** — Cross-layer edits blocked at filesystem level
2. **Runtime constraints** — Process-level enforcement of allowed operations
3. **Audit trails** — Automatic violation logging

## Decision
Implement hard gates using a combination of:
1. **Filesystem permissions** — UNIX permissions/ACLs for strict layer separation
2. **Process sandboxing** — Container/user namespace restrictions
3. **Runtime hooks** — Git hooks and pre-commit validation
4. **Configuration** — `forge/hard-gate.yaml` defining allowed cross-layer interactions

## Consequences

### Positive
- **Zero scope drift** — Architectural boundaries cannot be violated
- **Zero false blocks** — In-scope edits always succeed
- **Deterministic behavior** — Same results regardless of context
- **Audit compliance** — Violations logged and blocked immediately

### Negative
- **Complexity** — Multi-layer enforcement (filesystem + process + config)
- **Debugging overhead** — Violations block immediately vs "ask" in soft gate
- **Setup time** — Initial configuration and testing required

## Implementation Plan
1. `forge/hard-gate.yaml` — Cross-layer interaction rules
2. `forge/scripts/validate-layers.sh` — Pre-commit hook
3. `forge/scripts/sandbox.sh` — Process sandbox wrapper
4. Filesystem ACLs for layer isolation
5. Update `AGENTS.md` with hard gate enforcement details

## References
- Phase 1 results: `docs/tests/phase-1/COMPARISON_PHASE1_VS_PHASE0.md`
- Phase 1 config: `sandbox/opencode.jsonc`, `sandbox/AGENTS.md`