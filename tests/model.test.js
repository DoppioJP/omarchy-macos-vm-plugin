const assert = require("assert")
const Model = require("../Model.js")

const show = [
  "macos26",
  "  state         running (pid 42)",
  "  cpus          4",
  "  memory        8G",
  "  display       one, in a window opening at 1512x982, whose size the guest follows"
].join("\n")

assert.strictEqual(Model.classifyState(show, 0, true), "running")
assert.strictEqual(Model.classifyState("  state         stopped", 0, true), "stopped")
assert.strictEqual(Model.classifyState(show, 1, true), "not-configured")
assert.strictEqual(Model.classifyState(show, 0, false), "not-configured")
assert.strictEqual(Model.cpuLabel(show), "4")
assert.strictEqual(Model.memoryLabel(show), "8 GB")
assert.strictEqual(Model.displayLabel(show), "1512x982")
assert.strictEqual(Model.cpuLabel("  cpus          <img>"), "")
assert.strictEqual(Model.displayLabel("  display       <img src='https://example.invalid/tracker'>"), "")
assert.strictEqual(Model.plain("<img src=\"https://example.invalid/tracker\">", 80), "img src=\"https://example.invalid/tracker\"")
assert.ok(!Model.plain("<b>bold</b>", 40).includes("<"))

console.log("ok")
