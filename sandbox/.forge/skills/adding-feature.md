# Skill: Adding a Feature

1. Check `.forge/ARCHITECTURE.md` to confirm which module owns the feature.
2. Add data access in `db.ts`, business rules in `logic.ts`, and response shaping in `handler.ts`.
3. Do not skip layers by importing `db.ts` from `handler.ts`.
4. Reuse existing helpers and Node built-ins before proposing new dependencies.
5. Run `npm test` and `npm run typecheck`.
