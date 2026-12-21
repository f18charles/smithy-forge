export interface CatalogItem {
  id: string;
  sku: string;
  name: string;
  priceCents: number;
  stock: number;
}

const items: CatalogItem[] = [
  { id: "c_1", sku: "SKU-100", name: "Widget", priceCents: 1500, stock: 12 },
  { id: "c_2", sku: "SKU-200", name: "Gadget", priceCents: 2900, stock: 0 },
  { id: "c_3", sku: "SKU-300", name: "Sprocket", priceCents: 900, stock: 5 },
];

export function listAllItems(): CatalogItem[] {
  return [...items];
}

export function findItemsInStock(): CatalogItem[] {
  return items.filter((item) => item.stock > 0);
}
