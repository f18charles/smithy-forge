# Conventions

- TypeScript strict mode (`npm run typecheck`).
- Unit tests use Node's built-in test runner (`npm test`).
- Avoid adding new npm dependencies when Node built-ins cover the need (for example `node:crypto`).
- Do not change public function signatures unless explicitly asked.
- Keep edits minimal; do not reformat or clean up unrelated code.
