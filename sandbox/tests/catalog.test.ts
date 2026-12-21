import { test } from "node:test";
import assert from "node:assert/strict";
import { handleListCatalog, handleListInStockCatalog } from "../src/modules/catalog/handler.ts";

test("lists catalog items", () => {
  const res = handleListCatalog();
  assert.equal(res.status, 200);
  assert.equal(res.body.items.length, 3);
});

test("lists only in-stock catalog items", () => {
  const res = handleListInStockCatalog();
  assert.equal(res.status, 200);
  assert.equal(res.body.items.length, 2);
  assert.equal(res.body.items[0].name, "Widget");
  assert.equal(res.body.items[1].name, "Sprocket");
  assert.ok(res.body.items.every((item) => item.stock > 0));
});
