pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: root
  property var binds: []
  property var target: null
  property string conflict: ""

  readonly property string query: searchField.text.trim().toLowerCase()
  readonly property var rows: {
    const out = []
    for (const b of binds) {
      if (query && !b.label.toLowerCase().includes(query)
                && !b.combo.toLowerCase().includes(query)
                && !b.section.toLowerCase().includes(query)) continue
      if (!out.length || out[out.length - 1].section !== b.section) {
        out.push({ header: true, section: b.section })
      }
      out.push(b)
    }
    return out
  }

  function runHelper(args) {
    if (helper.running) return
    const script = decodeURIComponent(Qt.resolvedUrl("keybinds.py").toString().replace(/^file:\/\//, ""))
    helper.command = ["python3", script].concat(args)
    helper.running = true
  }

  function keyFromEvent(ev) {
    if (ev.key >= Qt.Key_A && ev.key <= Qt.Key_Z) return String.fromCharCode(ev.key)
    if (ev.key >= Qt.Key_0 && ev.key <= Qt.Key_9) return String.fromCharCode(ev.key)
    switch (ev.key) {
      case Qt.Key_Return:
      case Qt.Key_Enter: return "Enter"
      case Qt.Key_Escape: return "Esc"
      case Qt.Key_Tab:
      case Qt.Key_Backtab: return "Tab"
      case Qt.Key_Space: return "Space"
      case Qt.Key_Left: return "←"
      case Qt.Key_Right: return "→"
      case Qt.Key_Up: return "↑"
      case Qt.Key_Down: return "↓"
      case Qt.Key_Slash: return "/"
      case Qt.Key_BracketLeft: return "["
      case Qt.Key_BracketRight: return "]"
      case Qt.Key_Semicolon: return ";"
      case Qt.Key_Apostrophe: return "'"
      case Qt.Key_Print: return "Print"
      default: return ev.text ? ev.text.toUpperCase() : ""
    }
  }

  function modsFromEvent(ev) {
    const mods = []
    if (ev.modifiers & Qt.MetaModifier) mods.push("Super")
    if (ev.modifiers & Qt.ControlModifier) mods.push("Ctrl")
    if (ev.modifiers & Qt.ShiftModifier) mods.push("Shift")
    if (ev.modifiers & Qt.AltModifier) mods.push("Alt")
    return mods
  }

  Component.onCompleted: runHelper(["load"])

  Process {
    id: helper
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const data = JSON.parse(text)
          if (data.conflict) { root.conflict = data.conflict; return }
          if (data.binds) { root.binds = data.binds; root.target = null; root.conflict = "" }
        } catch (e) {}
      }
    }
  }

  PanelWindow {
    id: win
    visible: true
    implicitWidth: 620
    implicitHeight: 680
    color: "transparent"
    WlrLayershell.namespace: "hypr-keybinds"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
      anchors.fill: parent
      radius: 16
      color: Qt.rgba(0.08, 0.08, 0.11, 0.86)
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.14)
      clip: true

      // Header
      Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
        height: 44

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "Hyprland Keybinds"
          color: "#f2effa"
          font.family: "Onest"
          font.pixelSize: 20
          font.weight: Font.Medium
        }

        Rectangle {
          anchors { right: parent.right; verticalCenter: parent.verticalCenter }
          width: 30; height: 30; radius: 15
          color: closeHover.hovered ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.06)
          Text {
            anchors.centerIn: parent
            text: "✕"
            color: "#cbb6f8"
            font.pixelSize: 13
          }
          HoverHandler { id: closeHover; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: Qt.quit() }
        }
      }

      // Search
      Rectangle {
        id: searchBox
        anchors { top: header.bottom; left: parent.left; right: parent.right; leftMargin: 20; rightMargin: 20; topMargin: 4 }
        height: 40; radius: 10
        color: Qt.rgba(1, 1, 1, 0.06)
        border.width: 1
        border.color: searchField.activeFocus ? Qt.rgba(0.8, 0.71, 0.97, 0.55) : Qt.rgba(1, 1, 1, 0.1)

        TextField {
          id: searchField
          anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
          focus: !root.target
          background: null
          color: "#f2effa"
          placeholderText: "Search keybinds or click any row to rebind..."
          placeholderTextColor: Qt.rgba(1, 1, 1, 0.4)
          font.family: "Onest"
          font.pixelSize: 14
          Keys.onEscapePressed: {
            if (text.length > 0) text = ""
            else Qt.quit()
          }
        }
      }

      // List
      ListView {
        id: listView
        anchors {
          top: searchBox.bottom; bottom: parent.bottom; left: parent.left; right: parent.right
          topMargin: 12; bottomMargin: 16; leftMargin: 20; rightMargin: 20
        }
        clip: true
        spacing: 2
        model: root.rows
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        delegate: Item {
          id: rowItem
          required property var modelData
          width: listView.width
          height: modelData.header ? 32 : 42

          Text {
            visible: rowItem.modelData.header === true
            anchors { left: parent.left; bottom: parent.bottom; bottomMargin: 6 }
            text: rowItem.modelData.section || ""
            color: "#cbb6f8"
            font.family: "Onest"
            font.pixelSize: 12
            font.weight: Font.DemiBold
          }

          Rectangle {
            visible: !rowItem.modelData.header
            anchors.fill: parent
            radius: 9
            color: rowHover.hovered && rowItem.modelData.editable ? Qt.rgba(1, 1, 1, 0.07) : "transparent"

            Text {
              anchors { left: parent.left; leftMargin: 10; right: capRow.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
              text: rowItem.modelData.label || ""
              color: "#e6e1f2"
              elide: Text.ElideRight
              font.family: "Onest"
              font.pixelSize: 14
            }

            Row {
              id: capRow
              anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
              spacing: 5

              Repeater {
                model: rowItem.modelData.keys || []
                delegate: Rectangle {
                  required property string modelData
                  height: 24
                  width: Math.max(24, capText.implicitWidth + 14)
                  radius: 6
                  color: Qt.rgba(1, 1, 1, 0.08)
                  border.width: 1
                  border.color: Qt.rgba(1, 1, 1, 0.14)
                  Text {
                    id: capText
                    anchors.centerIn: parent
                    text: modelData
                    color: "#cbb6f8"
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                  }
                }
              }
            }

            HoverHandler { id: rowHover; cursorShape: rowItem.modelData.editable ? Qt.PointingHandCursor : Qt.ArrowCursor }
            TapHandler {
              enabled: rowItem.modelData.editable === true
              onTapped: {
                root.conflict = ""
                root.target = rowItem.modelData
                captureItem.forceActiveFocus()
              }
            }
          }
        }
      }

      // Rebind capture modal
      Rectangle {
        visible: !!root.target
        anchors.fill: parent
        color: Qt.rgba(0.04, 0.04, 0.06, 0.78)

        Item {
          id: captureItem
          focus: !!root.target
          anchors.fill: parent
          Keys.onPressed: function(ev) {
            if (!root.target) return
            if (ev.key === Qt.Key_Escape) {
              root.target = null
              root.conflict = ""
              searchField.forceActiveFocus()
              ev.accepted = true
              return
            }
            const isMod = [Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_Meta,
                           Qt.Key_Control, Qt.Key_Shift, Qt.Key_Alt].includes(ev.key)
            if (isMod) return
            const k = root.keyFromEvent(ev)
            if (!k) return
            const combo = root.modsFromEvent(ev).concat([k])
            root.runHelper(["set", String(root.target.line), combo.join(",")])
            ev.accepted = true
          }
        }

        Rectangle {
          anchors.centerIn: parent
          width: 360; height: 150; radius: 14
          color: "#171720"
          border.width: 1
          border.color: root.conflict ? "#f38ba8" : Qt.rgba(0.8, 0.71, 0.97, 0.45)

          Column {
            anchors.centerIn: parent
            spacing: 10
            width: parent.width - 40

            Text {
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              text: root.target ? root.target.label : ""
              color: "#f2effa"
              elide: Text.ElideRight
              font.family: "Onest"
              font.pixelSize: 16
              font.weight: Font.Medium
            }

            Text {
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              wrapMode: Text.WordWrap
              text: root.conflict
                    ? ("Already used by: " + root.conflict + "\nPress another shortcut or Esc")
                    : "Press new shortcut...\n(Esc to cancel)"
              color: root.conflict ? "#f38ba8" : "#cbb6f8"
              font.family: "Onest"
              font.pixelSize: 13
            }
          }
        }
      }
    }
  }
}
