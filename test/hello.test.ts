import assert from "node:assert/strict";
import { test } from "node:test";

import { hello } from "../lib/index.js";

test("returns the greeting from the native addon", () => {
	assert.equal(hello(), "Hello from C++!");
});
