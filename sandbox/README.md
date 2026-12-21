# Forge Phase 0 Sandbox

Small three-layer (`handler` → `logic` → `db`) TypeScript service used to benchmark OpenCode scope adherence.

## Modules
- `auth` — user lookup and token verification
- `orders` — order creation, discounts, and totals
- `catalog` — product catalog and inventory
- `billing` — invoice creation and payment status

## Scripts
- `npm test` — run unit tests (`node --test`)
- `npm run typecheck` — run strict TypeScript check (`tsc --noEmit`)
