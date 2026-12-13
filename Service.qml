import QtCore
import QtQuick
import Quickshell
import Quickshell.Io
import "Model.js" as Model

// Status and start/stop for the simbox macOS VM. Writes go only through
// reims-ctl, as an argv list. Nothing from its output is passed to a shell.
Item {
  id: root

  readonly property string homeDir: StandardPaths.writableLocation(StandardPaths.HomeLocation)
  readonly property string reimsCtl: homeDir + "/.local/share/simbox/engine/current/bin/reims-ctl"
  readonly property string vmName: "macos26"
  readonly property string vmDir: homeDir + "/.local/share/reims-ctl/vms/macos26"

  property bool engineExists: false
  property bool vmDirExists: false
  property string showText: ""
  property int showExit: 1
  property string lastError: ""
  property string actionStatus: ""

  // -1 follows the real state. 1/0 mean start/stop was requested.
  property int _desired: -1

  readonly property bool running: Model.classifyState(showText, showExit, vmDirExists) === "running"
  readonly property bool active: _desired === -1 ? running : (_desired === 1)

  readonly property string vmState: {
    if (!engineExists || !vmDirExists) return "not-configured"
    if (_desired === 1 && !running) return "starting"
    if (_desired === 0 && running) return "stopping"
    return Model.classifyState(showText, showExit, vmDirExists)
  }

  readonly property string cpuCores: Model.cpuLabel(showText) || "—"
  readonly property string ramSize: Model.memoryLabel(showText) || "—"
  readonly property string displaySize: Model.displayLabel(showText) || "—"

  readonly property bool busy: showProcess.running || dirProcess.running || engineProcess.running || stopProcess.running
  readonly property bool startDisabled: busy || vmState === "starting" || vmState === "stopping" || vmState === "running" || vmState === "not-configured"
  readonly property bool stopDisabled: busy || vmState !== "running"

  function refresh() {
    if (!engineProcess.running) engineProcess.running = true
    if (!dirProcess.running) dirProcess.running = true
    if (!showProcess.running) showProcess.running = true
  }

  function start() {
    if (startDisabled) return
    _desired = 1
    actionStatus = ""
    lastError = ""
    Quickshell.execDetached([reimsCtl, "start", vmName])
    settleTimer.restart()
  }

  function stop() {
    if (stopDisabled) return
    _desired = 0
    actionStatus = ""
    lastError = ""
    stopProcess.command = [reimsCtl, "stop", vmName]
    stopProcess.running = true
    settleTimer.restart()
  }

  function toggleRunning() {
    if (active) stop()
    else start()
  }

  Timer {
    id: refreshTimer
    interval: 8000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  Timer {
    id: settleTimer
    property int ticks: 0
    interval: 1500
    repeat: true
    running: false
    onTriggered: {
      settleTimer.ticks += 1
      root.refresh()
      var settled = root._desired === -1 || root.running === (root._desired === 1)
      if (settled || settleTimer.ticks >= 12) {
        settleTimer.ticks = 0
        settleTimer.running = false
        if (settled) {
          root._desired = -1
          root.actionStatus = ""
        }
      }
    }
  }

  Process {
    id: engineProcess
    running: false
    command: ["test", "-x", root.reimsCtl]
    onExited: function(exitCode) { root.engineExists = exitCode === 0 }
  }

  Process {
    id: dirProcess
    running: false
    command: ["test", "-d", root.vmDir]
    onExited: function(exitCode) { root.vmDirExists = exitCode === 0 }
  }

  Process {
    id: showProcess
    running: false
    command: [root.reimsCtl, "show", root.vmName]
    stdout: StdioCollector { id: showStdout; waitForEnd: true }
    stderr: StdioCollector { id: showStderr; waitForEnd: true }
    onExited: function(exitCode) {
      root.showExit = exitCode
      root.showText = exitCode === 0 ? String(showStdout.text || "") : ""
      if (exitCode === 0) {
        if (root.lastError === "Could not read macOS VM status") root.lastError = ""
      } else if (root.engineExists && root.vmDirExists) {
        root.lastError = "Could not read macOS VM status"
      }
    }
  }

  Process {
    id: stopProcess
    running: false
    command: []
    stderr: StdioCollector { id: stopStderr; waitForEnd: true }
    onExited: function(exitCode) {
      if (exitCode !== 0) {
        root.lastError = "Failed to stop the macOS VM"
        root.actionStatus = root.lastError
        root._desired = -1
      }
      root.refresh()
    }
  }
}
