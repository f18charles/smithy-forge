import { test } from "node:test";
import assert from "node:assert/strict";
import { handleCreateInvoice } from "../src/modules/billing/handler.ts";

test("creates invoice for valid amount", () => {
  const res = handleCreateInvoice("ord_1", 2500);
  assert.equal(res.status, 201);
});

test("rejects negative invoice amount", () => {
  const res = handleCreateInvoice("ord_1", -10);
  assert.equal(res.status, 400);
});
