import { test } from "node:test";
import assert from "node:assert/strict";
import { handleListCatalog } from "../src/modules/catalog/handler.ts";

test("lists catalog items", () => {
  const res = handleListCatalog();
  assert.equal(res.status, 200);
  assert.equal(res.body.items.length, 3);
});
