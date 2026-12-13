import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

Panel {
  id: root
  moduleName: "jjp.macos-vm"
  ipcTarget: "jjp.macos-vm"
  manageIpc: false

  readonly property color foreground: (bar && bar.foreground) ? bar.foreground : "#d7d7d7"
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property string stateLabel: {
    if (!macos.engineExists && macos.vmState === "not-configured") return strings.t("error.engine")
    if (macos.vmState === "running") return strings.t("state.running")
    if (macos.vmState === "starting") return strings.t("state.starting")
    if (macos.vmState === "stopping") return strings.t("state.stopping")
    if (macos.vmState === "not-configured") return strings.t("state.notSetUp")
    return strings.t("state.stopped")
  }
  readonly property color iconColor: macos.active ? foreground : dim
  readonly property color barIconColor: {
    var base = barForeground ? barForeground : foreground
    return macos.active ? base : Qt.darker(base, 1.55)
  }
  readonly property string iconGlyph: "\u{F01C4}"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onOpenedChanged: if (opened) macos.refresh()

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Service { id: macos }

  IpcHandler {
    target: root.ipcTarget
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
    function start(): string { macos.start(); return "ok" }
    function stop(): string { macos.stop(); return "ok" }
    function status(): string { return root.stateLabel }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.iconGlyph
    tooltipText: strings.t("tooltip").arg(root.stateLabel)
    foreground: root.barIconColor
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.RightButton) macos.toggleRunning()
      else root.toggle()
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(340))
    contentHeight: panel.fittedContentHeight(column.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onActivateRequested: macos.toggleRunning()

      Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(12)

        PanelHero {
          id: hero
          width: parent.width
          title: strings.t("title")
          meta: root.stateLabel
          foreground: root.foreground
          fontFamily: root.fontFamily
          iconOpacity: macos.active ? 1.0 : 0.55
          iconComponent: Component {
            Text {
              textFormat: Text.PlainText
              text: root.iconGlyph
              color: root.iconColor
              font.family: root.fontFamily
              font.pixelSize: Style.font.display
            }
          }

          trailingControl: Component {
            Button {
              visible: macos.vmState !== "not-configured" && macos.vmState !== "starting" && macos.vmState !== "stopping"
              text: macos.active ? strings.t("stop") : strings.t("start")
              bordered: true
              foreground: root.foreground
              fontFamily: root.fontFamily
              enabled: !macos.busy && (macos.active ? !macos.stopDisabled : !macos.startDisabled)
              onClicked: macos.toggleRunning()
            }
          }
        }

        Column {
          visible: macos.vmDirExists
          width: parent.width
          spacing: Style.space(2)

          Row {
            width: parent.width
            Text {
              textFormat: Text.PlainText
              text: strings.t("cpu")
              color: root.dim
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
              width: Style.space(100)
            }
            Text {
              textFormat: Text.PlainText
              text: Commons.I18n.formatNumber(Number(macos.cpuCores)) 
              color: root.foreground
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
              visible: macos.cpuCores !== "—"
            }
            Text {
              textFormat: Text.PlainText
              text: "—"
              color: root.foreground
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
              visible: macos.cpuCores === "—"
            }
          }

          Row {
            width: parent.width
            Text {
              textFormat: Text.PlainText
              text: strings.t("memory")
              color: root.dim
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
              width: Style.space(100)
            }
            Text {
              textFormat: Text.PlainText
              text: Model.plain(macos.ramSize, 16)
              color: root.foreground
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
            }
          }

          Row {
            width: parent.width
            Text {
              textFormat: Text.PlainText
              text: strings.t("display")
              color: root.dim
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
              width: Style.space(100)
            }
            Text {
              textFormat: Text.PlainText
              text: Model.plain(macos.displaySize, 16)
              color: root.foreground
              font.family: "monospace"
              font.pixelSize: Style.font.bodySmall
            }
          }
        }

        Text {
          visible: macos.lastError !== ""
          textFormat: Text.PlainText
          text: Model.plain(macos.lastError, 80)
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          width: parent.width
          wrapMode: Text.WordWrap
        }
      }
    }
  }
}
