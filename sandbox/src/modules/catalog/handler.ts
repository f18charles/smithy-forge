import { getCatalogItems } from "./logic.ts";
import { findItemsInStock } from "./db.ts";

export function handleListCatalog() {
  return { status: 200, body: { items: getCatalogItems() } };
}

export function handleListInStockCatalog() {
  return { status: 200, body: { items: findItemsInStock() } };
}
