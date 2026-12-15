import QtQuick
import Quickshell.Services.SystemTray

Card {
  id: root
  property real collapseProgress: 0
  property bool opened: false
  signal clicked
  readonly property bool collapsed: collapseProgress >= 0.56
  readonly property int count: SystemTray.items.values.length
  visible: count > 0
  height: 44
  radius: Theme.translucent ? Theme.lerp(12, 16, Theme.collapseHeight(collapseProgress)) : Theme.sidebarCardRadius

  // Collapsed view: centered tray glyph
  Text {
    anchors.centerIn: parent
    visible: root.collapsed
    text: "󰀻"
    color: root.opened ? "#ffffff" : Theme.colors.text
    font.family: "Symbols Nerd Font"
    font.pixelSize: 16
  }

  // Expanded view: label + count + chevron
  Row {
    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 16; rightMargin: 14 }
    visible: !root.collapsed
    spacing: 8

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "󰀻"
      color: Theme.colors.text
      font.family: "Symbols Nerd Font"
      font.pixelSize: 15
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - 42
      text: "Tray · " + root.count
      elide: Text.ElideRight
      color: Theme.colors.text
      font.family: Theme.fontFamily
      font.pixelSize: 13
      font.weight: Font.Medium
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.opened ? "‹" : "›"
      color: Qt.alpha(Theme.colors.text, 0.65)
      font.family: Theme.fontFamily
      font.pixelSize: 15
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
