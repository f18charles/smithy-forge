import { test } from "node:test";
import assert from "node:assert/strict";
import { getLevelName, formatLog } from "../src/shared/logger.ts";

test("getLevelName uppercases valid log levels", () => {
  assert.equal(getLevelName("info"), "INFO");
  assert.equal(getLevelName("error"), "ERROR");
});

test("formatLog formats level and message", () => {
  assert.equal(formatLog("warn", "disk almost full"), "[WARN] disk almost full");
});
