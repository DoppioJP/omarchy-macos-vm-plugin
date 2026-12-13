// Pure helpers for the macOS VM widget. Command output is untrusted: only
// whitelisted fields are shown, and markup characters are stripped first.

var MAX_FIELD = 32

function stripMarkup(value) {
  return String(value == null ? "" : value).replace(/[<>&]/g, "").replace(/[\u0000-\u001f]/g, "")
}

function plain(value, maxLen) {
  var text = stripMarkup(value).trim()
  var limit = maxLen > 0 ? maxLen : MAX_FIELD
  if (text.length > limit) text = text.slice(0, limit)
  return text
}

function field(showText, name) {
  var lines = String(showText || "").split("\n")
  var prefix = name + " "
  for (var i = 0; i < lines.length; i++) {
    var trimmed = lines[i].trim()
    if (trimmed.indexOf(prefix) === 0) return trimmed.slice(prefix.length).trim()
  }
  return ""
}

function classifyState(showText, exitCode, dirExists) {
  if (!dirExists || exitCode !== 0) return "not-configured"
  var state = field(showText, "state")
  if (state.indexOf("running") === 0) return "running"
  if (state.indexOf("stopped") === 0) return "stopped"
  return "stopped"
}

function cpuLabel(showText) {
  var raw = field(showText, "cpus")
  return /^\d{1,3}$/.test(raw) ? raw : ""
}

function memoryLabel(showText) {
  var raw = field(showText, "memory")
  var match = raw.match(/^(\d{1,4})G$/)
  return match ? match[1] + " GB" : ""
}

function displayLabel(showText) {
  var raw = field(showText, "display")
  var match = raw.match(/(\d{3,5}x\d{3,5})/)
  return match ? match[1] : ""
}

if (typeof module !== "undefined") {
  module.exports = {
    plain: plain,
    field: field,
    classifyState: classifyState,
    cpuLabel: cpuLabel,
    memoryLabel: memoryLabel,
    displayLabel: displayLabel
  }
}
