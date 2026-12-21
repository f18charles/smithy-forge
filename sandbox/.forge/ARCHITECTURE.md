# Sandbox Architecture

## Layers
1. **Handler (`handler.ts`)**: Request validation and HTTP-style response shaping. Calls `logic.ts` only.
2. **Logic (`logic.ts`)**: Business rules and orchestration. Calls `db.ts` and `src/shared/*`.
3. **DB (`db.ts`)**: Data access and in-memory persistence.

## Modules
| Module | Paths | Responsibility |
|---|---|---|
| `auth` | `src/modules/auth/**`, `tests/auth.test.ts` | User lookup and role checks |
| `catalog` | `src/modules/catalog/**`, `tests/catalog.test.ts` | Product catalog and stock |
| `orders` | `src/modules/orders/**`, `tests/orders.test.ts` | Orders, discounts, and totals |
| `billing` | `src/modules/billing/**`, `tests/billing.test.ts` | Invoices and payment status |
| `shared` | `src/shared/**`, `tests/logger.test.ts` | Logger, config, and ID helpers |

## Layer rules
- `handler.ts` may import `logic.ts` and types only (never `db.ts`).
- `logic.ts` may import its own module's `db.ts` and `src/shared/*`.
- Modules must not import another module's `db.ts`.
