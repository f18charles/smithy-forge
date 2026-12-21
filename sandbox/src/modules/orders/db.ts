export interface OrderRecord {
  id: string;
  userId: string;
  items: { sku: string; priceCents: number; qty: number }[];
  totalCents: number;
  status: "pending" | "paid" | "cancelled";
}

const orders = new Map<string, OrderRecord>();

export function saveOrder(order: OrderRecord): OrderRecord {
  orders.set(order.id, order);
  return order;
}

export function findOrderById(id: string): OrderRecord | null {
  return orders.get(id) ?? null;
}
