pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: root
  property bool armed: false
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
    running: true
    interval: 400
    onTriggered: root.armed = true
  }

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

  Connections {
    target: NiriMsg
    function onOsdLayoutSwitched(layoutName) {
      if (!layoutName) return
      root.activeLayout = layoutName
      root.osdShown = false
      root.kbdShown = true
      kbdHideTimer.restart()
    }
  }

  FileView {
    id: osdStateFile
    path: "/tmp/hypr-osd"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      if (!root.armed) return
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
    screen: Quickshell.screens.find(s => s.name === NiriMsg.focusedOutputName) ?? null
    visible: root.kbdShown
    color: "transparent"
    BackgroundEffect.blurRegion: kbdBlur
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
      id: kbdCard
      anchors.fill: parent
      radius: 16
      color: Qt.rgba(0, 0, 0, 0.22)
      border.width: 1
      border.color: Qt.alpha("#F9EFFF", 0.12)
      antialiasing: true

      Region {
        id: kbdBlur
        item: kbdCard
        radius: kbdCard.radius
      }

      Column {
        x: 16; y: 16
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
              color: row.active ? "#ffffff" : Qt.rgba(1, 1, 1, 0.6)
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
                width: 12; height: 12; radius: 6
                color: "#ffffff"
                visible: row.active
              }
            }
          }
        }
      }
    }
  }

  // Pond-style frosted glass OSD (volume, brightness, mute, mic, caps)
  PanelWindow {
    screen: Quickshell.screens.find(s => s.name === NiriMsg.focusedOutputName) ?? null
    visible: root.osdShown
    color: "transparent"
    BackgroundEffect.blurRegion: osdBlur
    implicitWidth: root.osdKind === "dots" ? 214 : Math.max(214, statusRow.implicitWidth + 32)
    implicitHeight: 42
    anchors { bottom: true }
    margins.bottom: 64
    WlrLayershell.namespace: "hypr-kbd-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    Rectangle {
      id: osdCard
      anchors.fill: parent
      radius: 16
      color: Qt.rgba(0, 0, 0, 0.22)
      border.width: 1
      border.color: Qt.alpha("#F9EFFF", 0.12)
      antialiasing: true

      Region {
        id: osdBlur
        item: osdCard
        radius: osdCard.radius
      }

      Item {
        visible: root.osdKind === "dots"
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14

        Text {
          id: osdGlyph
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdIcon
          color: root.osdAccent ? Qt.rgba(1, 1, 1, 0.55) : "#ffffff"
          font.family: "Symbols Nerd Font"
          font.pixelSize: 15
        }

        Item {
          id: sliderBox
          readonly property real clamped: Math.max(0, Math.min(1, root.osdValue))
          readonly property real knobCenterX: 13 + clamped * (width - 26)
          anchors.left: osdGlyph.right
          anchors.leftMargin: 12
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          height: 28

          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 0
            width: parent.width
            height: 12
            radius: 6
            color: root.osdAccent ? "transparent" : Qt.rgba(1, 1, 1, 0.20)
            border.width: root.osdAccent ? 1 : 0
            border.color: Qt.rgba(1, 1, 1, 0.22)
          }

          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: root.osdAccent ? 5 : 1
            width: Math.max(0, sliderBox.knobCenterX - x)
            height: root.osdAccent ? 2 : 10
            radius: root.osdAccent ? 1 : 5
            color: root.osdAccent ? Qt.rgba(1, 1, 1, 0.45) : "#ffffff"
          }

          Rectangle {
            x: sliderBox.knobCenterX - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 26
            radius: 13
            color: root.osdAccent ? Qt.rgba(0, 0, 0, 0.38) : "#ffffff"
            border.width: root.osdAccent ? 1 : 0
            border.color: Qt.rgba(1, 1, 1, 0.32)

            Text {
              anchors.centerIn: parent
              text: Math.round(sliderBox.clamped * 100)
              color: root.osdAccent ? "#ffffff" : "#111116"
              font.family: "Onest"
              font.pixelSize: 10
              font.weight: Font.Bold
            }
          }
        }
      }

      Row {
        id: statusRow
        visible: root.osdKind === "status"
        anchors.centerIn: parent
        spacing: 10

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdIcon
          color: root.osdAccent ? "#ffffff" : Qt.rgba(1, 1, 1, 0.72)
          font.family: "Symbols Nerd Font"
          font.pixelSize: 15
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: root.osdLabel
          color: root.osdAccent ? "#ffffff" : Qt.rgba(1, 1, 1, 0.78)
          font.family: "Onest"
          font.pixelSize: 13
          font.weight: Font.Medium
        }
      }
    }
  }
}
