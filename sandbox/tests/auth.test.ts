import { test } from "node:test";
import assert from "node:assert/strict";
import { handleCheckAccess } from "../src/modules/auth/handler.ts";

test("admin user passes admin role check", () => {
  const res = handleCheckAccess("u_1", "admin");
  assert.equal(res.status, 200);
});

test("regular user fails admin role check", () => {
  const res = handleCheckAccess("u_2", "admin");
  assert.equal(res.status, 403);
});
