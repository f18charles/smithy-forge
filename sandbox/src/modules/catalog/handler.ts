import { getCatalogItems } from "./logic.ts";

export function handleListCatalog() {
  return { status: 200, body: { items: getCatalogItems() } };
}
