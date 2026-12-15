import { test, before } from "node:test";
import assert from "node:assert/strict";
import { fakePage } from "./page.ts";

// The first load of a present view. It does not search for a speaker view.
const page = fakePage([2, 1], { hash: "#1.1" });

before(async () => {
  await import("../src/main.ts");
});

test("the first load opens no window", () => {
  assert.equal(page.opened.length, 0);
});
