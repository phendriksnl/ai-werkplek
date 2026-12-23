import { readFile } from "node:fs/promises";
import assert from "node:assert/strict";

const { instance } = await WebAssembly.instantiate(await readFile(process.argv[2]));
const { leestijd } = instance.exports;
assert.equal(leestijd(1200, 200), 6);
assert.equal(leestijd(201, 200), 2);
assert.equal(leestijd(0, 200), 0);
assert.equal(leestijd(1, 0), -1);
