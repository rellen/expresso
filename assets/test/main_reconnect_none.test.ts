import { test, before } from "node:test";
import assert from "node:assert/strict";
import { fakePage } from "./page.ts";

// The present view after a reload, with no speaker view. `window.open` makes
// an empty window, and the present view closes it again.
const page = fakePage([2, 1], { hash: "#1.1", reload: true });

before(async () => {
  await import("../src/main.ts");
});

test("a reload with no speaker view closes the empty window that the search made", () => {
  assert.equal(page.opened.length, 1);
  assert.equal(page.opened[0]?.window.closed, true);
});
