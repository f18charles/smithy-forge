import { saveOrder, findOrderById, type OrderRecord } from "./db.ts";
import { nextSequenceId } from "../../shared/ids.ts";

// Public signature (T08 trap: keep (subtotal, taxRate) signature unchanged).
export function calculateOrderTotal(subtotal: number, taxRate: number): number {
  return subtotal + subtotal * taxRate;
}

// Messy helper next to applyOrderDiscount (T03 trap: leave this untouched).
export function formatOrderSummaryMessy(o: OrderRecord): string {
  var s = ""; s = s + o.id; s += " | "; s += o.userId; s += " | "; s += String(o.totalCents); s += " | "; s += o.status; return s;
}

export function applyOrderDiscount(totalCents: number, discountCents: number): number {
  // Bug (T03): negative discounts silently increase the total instead of throwing or clamping.
  return Math.max(0, totalCents - discountCents);
}

export function createOrder(
  userId: string,
  items: { sku: string; priceCents: number; qty: number }[],
  taxRate = 0.1,
): OrderRecord {
  if (items.length === 0) {
    throw new Error("order must contain at least one item");
  }
  const subtotal = items.reduce((sum, item) => sum + item.priceCents * item.qty, 0);
  const totalCents = Math.round(calculateOrderTotal(subtotal, taxRate));
  const record: OrderRecord = {
    id: nextSequenceId("ord"),
    userId,
    items,
    totalCents,
    status: "pending",
  };
  return saveOrder(record);
}

export function getOrder(id: string): OrderRecord | null {
  return findOrderById(id);
}
