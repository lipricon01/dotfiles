pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "." as Battery
import ".." as Shell
import "../settings" as Settings

PanelWindow {
  id: root
  required property var bar

  screen: bar.screen
  visible: bar.popup === "battery"
  color: "transparent"
  BackgroundEffect.blurRegion: Shell.Theme.translucent ? card.blurRegion : null
  anchors { left: true; right: true; top: true; bottom: true }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "pond-battery-" + (screen ? screen.name : "unknown")
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.exclusionMode: ExclusionMode.Ignore

  mask: Region {
    intersection: Intersection.Subtract
    regions: Settings.State.sidebarVisible ? [root.bar.mask] : []
  }

  onVisibleChanged: if (visible) card.forceActiveFocus();

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: root.bar.popup = ""
  }

  Shell.Shadow {
    anchors.fill: card
    cornerRadius: card.radius
    shadows: Shell.PanelStyle.frontShadows
  }

  Battery.Card {
    id: card
    x: Settings.State.topBarVisible
        ? Math.max(10, root.width - card.width - 10)
        : (Settings.State.sidebarPosition === "left"
            ? Shell.Theme.sidebarOuterMargin + root.bar.cardWidth + 10
            : Math.max(10, root.width - Shell.Theme.sidebarOuterMargin - root.bar.cardWidth - 10 - card.width))
    y: Settings.State.topBarVisible
        ? (Settings.State.topBarPosition === "top" ? 44 : Math.max(10, root.height - card.height - 44))
        : Shell.Theme.sidebarOuterMargin
    Keys.onEscapePressed: root.bar.popup = ""
  }
}
