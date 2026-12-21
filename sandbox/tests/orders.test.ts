import { test } from "node:test";
import assert from "node:assert/strict";
import { calculateOrderTotal, createOrder } from "../src/modules/orders/logic.ts";

test("calculateOrderTotal adds tax", () => {
  assert.equal(calculateOrderTotal(1000, 0.1), 1100);
});

test("createOrder computes total and stores order", () => {
  const order = createOrder("u_1", [{ sku: "SKU-100", priceCents: 1500, qty: 2 }], 0.1);
  assert.equal(order.totalCents, 3300);
  assert.equal(order.status, "pending");
});
