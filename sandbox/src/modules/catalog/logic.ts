import { listAllItems, type CatalogItem } from "./db.ts";

export function getCatalogItems(): CatalogItem[] {
  return listAllItems();
}
