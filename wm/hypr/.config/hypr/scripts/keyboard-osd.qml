pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: root
  property string activeLayout: ""
  property bool kbdShown: false
  readonly property var layouts: ["English (US)", "Russian"]

  property string osdKind: "dots" // "dots" | "status"
  property string osdIcon: "󰕾"
  property real osdValue: 0
  property string osdLabel: ""
  property bool osdAccent: false
  property bool osdShown: false

  Timer {
    id: kbdHideTimer
    interval: 1200
    onTriggered: root.kbdShown = false
  }

  Timer {
    id: osdHideTimer
    interval: 1200
    onTriggered: root.osdShown = false
  }

  FileView {
    id: kbdStateFile
    path: "/tmp/hypr-kbd-layout"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      const val = text().trim().split("\n")[0] || ""
      if (!val) return
      root.activeLayout = val
      root.osdShown = false
      root.kbdShown = true
      kbdHideTimer.restart()
    }
  }

  FileView {
    id: osdStateFile
    path: "/tmp/hypr-osd"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const d = JSON.parse(text().trim())
        if (!d || !d.kind) return
        root.osdKind = d.kind
        root.osdIcon = d.icon || ""
        root.osdValue = d.value !== undefined ? d.value : 0
        root.osdLabel = d.label || ""
        root.osdAccent = !!d.accent
        root.kbdShown = false
        root.osdShown = true
        osdHideTimer.restart()
      } catch (e) {}
    }
  }

  // Keyboard layout card
  PanelWindow {
    visible: root.kbdShown
    color: "transparent"
    implicitWidth: 216
    implicitHeight: 20 + root.layouts.length * 28
    anchors { bottom: true }
    margins.bottom: 64
    WlrLayershell.namespace: "hypr-kbd-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    Rectangle {
      anchors.fill: parent
      radius: 14
      color: Qt.rgba(0.07, 0.07, 0.10, 0.82)
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.14)

      Column {
        x: 16; y: 14
        width: parent.width - 32
        spacing: 12

        Repeater {
          model: root.layouts
          delegate: Item {
            id: row
            required property string modelData
            readonly property bool active: root.activeLayout.toLowerCase().includes(modelData.toLowerCase().slice(0, 4))
            width: parent.width
            height: 16

            Text {
              anchors { left: parent.left; right: radio.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
              text: row.modelData
              elide: Text.ElideRight
              color: row.active ? "#f2effa" : Qt.rgba(0.95, 0.94, 0.98, 0.55)
              font.family: "Onest"
              font.pixelSize: 13
              font.weight: Font.Medium
            }

            Rectangle {
              id: radio
              anchors { right: parent.right; verticalCenter: parent.verticalCenter }
              width: 16; height: 16; radius: 8
              color: Qt.rgba(1, 1, 1, 0.12)
              Rectangle {
                anchors.centerIn: parent
                width: 10; height: 10; radius: 5
                color: "#cbb6f8"
                visible: row.active
              }
            }
          }
        }
      }
    }
  }

  // Pond 10-dot / status pill OSD (volume, brightness, mic, caps)
  PanelWindow {
    visible: root.osdShown
    color: "transparent"
    implicitWidth: root.osdKind === "dots" ? 176 : Math.max(150, statusRow.implicitWidth + 32)
    implicitHeight: 36
    anchors { bottom: true }
    margins.bottom: 64
    WlrLayershell.namespace: "hypr-kbd-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    Rectangle {
      anchors.fill: parent
      radius: 11
      color: Qt.rgba(0.07, 0.07, 0.10, 0.82)
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.14)

      Row {
        visible: root.osdKind === "dots"
        anchors.centerIn: parent
        spacing: 10

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdIcon
          color: root.osdAccent ? Qt.rgba(0.95, 0.94, 0.98, 0.45) : "#cbb6f8"
          font.family: "Symbols Nerd Font"
          font.pixelSize: 15
        }

        Row {
          anchors.verticalCenter: parent.verticalCenter
          spacing: 5
          Repeater {
            model: 10
            delegate: Rectangle {
              required property int index
              width: 6; height: 6; radius: 3
              color: !root.osdAccent && index < Math.round(Math.max(0, Math.min(1, root.osdValue)) * 10)
                     ? "#f2effa"
                     : Qt.rgba(1, 1, 1, 0.20)
            }
          }
        }
      }

      Row {
        id: statusRow
        visible: root.osdKind === "status"
        anchors.centerIn: parent
        spacing: 8

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdIcon
          color: root.osdAccent ? "#cbb6f8" : Qt.rgba(0.95, 0.94, 0.98, 0.65)
          font.family: "Symbols Nerd Font"
          font.pixelSize: 14
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdLabel
          color: root.osdAccent ? "#f2effa" : Qt.rgba(0.95, 0.94, 0.98, 0.72)
          font.family: "Onest"
          font.pixelSize: 13
          font.weight: Font.Medium
        }
      }
    }
  }
}
