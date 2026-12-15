import QtQuick
import Quickshell
import Quickshell.Wayland
import "settings" as Settings
import "calendar" as Calendar
import "media" as Media
import "minimap" as Minimap
import "notifications" as Notifications

PanelWindow {
  id: root
  required property bool expanded
  required property var panelHost
  property string popup: ""
  property real collapseProgress: expanded ? 0 : 1
  signal toggleRequested
  readonly property real cardWidth: Theme.lerp(Theme.sidebarCardExpandedWidth,
      Theme.sidebarCardCollapsedWidth, Theme.collapseWidth(collapseProgress))
  readonly property real notificationCardCenterY: mainStack.y + notificationCard.y + 24
  readonly property bool fullscreenCovered: controls.fullscreenCovered
  readonly property real controlsHeight: controls.height
  readonly property bool panelOpen: panelHost ? panelHost.panelOpen : false

  function dismissPanels() { if (panelHost) panelHost.dismissPanels(); }
  function togglePanel(name) { if (panelHost) panelHost.togglePanel(name); }
  function togglePopup(name) {
    dismissPanels();
    Notifications.State.closePanel();
    popup = popup === name ? "" : name;
  }

  Connections {
    target: Settings.State
    function onOpening() {
      root.dismissPanels();
      root.popup = "";
      Notifications.State.closePanel();
    }
  }
  Connections {
    target: Notifications.State
    function onPanelOpenChanged() { if (Notifications.State.panelOpen) root.popup = ""; }
  }

  color: "transparent"
  BackgroundEffect.blurRegion: Theme.translucent ? cardBlur : null
  onHeightChanged: cardBlur.changed()
  Region {
    id: cardBlur
    regions: [timeCard.blurRegion, workspacesCard.blurRegion, mediaCard.blurRegion,
      notificationCard.blurRegion, trayCard.blurRegion, controls.blurRegion]
  }

  implicitWidth: Math.ceil(Theme.sidebarOuterMargin * 2 + Theme.sidebarCardExpandedWidth)
  mask: Region {
    x: Settings.State.sidebarPosition === "left"
        ? 0
        : Math.floor(root.width - Theme.sidebarOuterMargin - Math.max(root.cardWidth, workspacesCard.width, mediaCard.width, controls.width) - 8)
    width: Math.ceil(Theme.sidebarOuterMargin + Math.max(root.cardWidth,
        workspacesCard.width, mediaCard.width, controls.width) + 8)
    height: root.height
    Region {
      y: Math.ceil(mainStack.y + mainStack.height)
      width: root.width
      height: Math.max(0, Math.floor(bottomStack.y) - y)
      intersection: Intersection.Subtract
    }
  }
  anchors {
    left: Settings.State.sidebarPosition === "left"
    right: Settings.State.sidebarPosition === "right"
    top: true
    bottom: true
  }
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "pond-sidebar"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  WlrLayershell.exclusionMode: ExclusionMode.Normal
  exclusiveZone: Settings.State.sidebarVisible
      ? Theme.sidebarOuterMargin + (expanded
          ? Theme.sidebarCardExpandedWidth : Theme.sidebarCardCollapsedWidth)
      : 0
  Behavior on collapseProgress { Motion {} }

  Column {
    id: mainStack
    x: Settings.State.sidebarPosition === "left"
        ? Theme.sidebarOuterMargin
        : root.width - Theme.sidebarOuterMargin - root.cardWidth
    y: Theme.sidebarOuterMargin
    spacing: Theme.sidebarCardGap

    Calendar.Clock {
      id: timeCard
      width: root.cardWidth
      collapseProgress: root.collapseProgress
      onClicked: root.togglePopup("calendar")
      onBatteryClicked: root.togglePopup("battery")
    }

    Minimap.Map {
      id: workspacesCard
      screen: root.screen
      collapseProgress: root.collapseProgress
      maximumHeight: Math.max(64,
          bottomStack.y - Theme.sidebarCardGap - mainStack.y
          - timeCard.height - mediaCard.height - notificationCard.height
          - Theme.sidebarCardGap * (2 + (mediaCard.visible ? 1 : 0)))
      onFocusRequested: workspaceId => NiriMsg.focusWorkspace(workspaceId)
      onWindowRequested: windowId => NiriMsg.focusWindow(windowId)
      onAddRequested: workspaceId => NiriMsg.openLauncher(workspaceId)
    }

    Media.Player {
      id: mediaCard
      collapseProgress: root.collapseProgress
    }

    Notifications.SidebarCard {
      id: notificationCard
      width: root.cardWidth
      collapseProgress: root.collapseProgress
      onPanelRequested: { root.dismissPanels(); Notifications.State.togglePanel(root.screen.name, false); }
    }
  }

  Column {
    id: bottomStack
    onYChanged: cardBlur.changed()
    x: Settings.State.sidebarPosition === "left"
        ? Theme.sidebarOuterMargin
        : root.width - Theme.sidebarOuterMargin - controls.width
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Theme.sidebarOuterMargin
    width: controls.width
    spacing: Theme.sidebarCardGap
    TrayCard {
      id: trayCard
      width: root.cardWidth
      collapseProgress: root.collapseProgress
      opened: root.panelHost ? root.panelHost.trayOpen : false
      onClicked: root.togglePanel("tray")
    }
    BottomControls {
      id: controls
      collapseProgress: root.collapseProgress
      wifiOpen: root.panelHost ? root.panelHost.wifiOpen : false
      soundOpen: root.panelHost ? root.panelHost.audioOpen : false
      settingsOpen: Settings.State.opened && Settings.State.outputName === root.screen.name
      onWifiClicked: root.togglePanel("wifi")
      onSoundClicked: root.togglePanel("audio")
      onSettingsClicked: Settings.State.toggle(root.screen.name)
      onCollapseClicked: root.toggleRequested()
    }
  }
}
