import QtQuick
import Quickshell
import Quickshell.Wayland
import "audio" as Audio
import "bluetooth" as Bluetooth
import "notifications" as Notifications
import "settings" as Settings
import "wifi" as Wifi

PanelWindow {
  id: root
  required property var bar

  screen: bar.screen
  property string pendingPanel: ""
  property bool animatingOut: false
  readonly property bool panelOpen: wifiPanel.opened || audioPanel.opened || bluetoothPanel.opened || trayPanel.opened
  readonly property bool wifiOpen: wifiPanel.opened
  readonly property bool audioOpen: audioPanel.opened
  readonly property bool bluetoothOpen: bluetoothPanel.opened
  readonly property bool trayOpen: trayPanel.opened
  readonly property var panels: ({ wifi: wifiPanel, audio: audioPanel, bluetooth: bluetoothPanel })

  visible: panelOpen || animatingOut
  color: "transparent"
  anchors { left: true; right: true; top: true; bottom: true }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "pond-panels-" + (screen ? screen.name : "unknown")
  WlrLayershell.keyboardFocus: panelOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  WlrLayershell.exclusionMode: ExclusionMode.Ignore

  BackgroundEffect.blurRegion: Theme.translucent ? hostBlur : null
  Region {
    id: hostBlur
    regions: [wifiPanel.blurRegion, audioPanel.blurRegion, bluetoothPanel.blurRegion, trayPanel.blurRegion]
  }

  onPanelOpenChanged: {
    if (panelOpen) {
      hideDelay.stop();
      animatingOut = false;
    } else {
      animatingOut = true;
      hideDelay.restart();
    }
  }

  Timer {
    id: hideDelay
    interval: 220
    onTriggered: root.animatingOut = false
  }

  Timer {
    id: panelSwitchDelay
    interval: 200
    onTriggered: {
      if (root.pendingPanel === "tray") trayPanel.opened = true;
      else if (root.panels[root.pendingPanel]) root.panels[root.pendingPanel].open();
      root.pendingPanel = "";
    }
  }

  function dismissPanels() {
    panelSwitchDelay.stop();
    pendingPanel = "";
    trayPanel.opened = false;
    for (const panel of Object.values(panels)) panel.closeAll();
  }

  function togglePanel(name) {
    const isTray = name === "tray";
    const panel = isTray ? null : panels[name];
    if (!isTray && !panel) return;
    const wasOpen = isTray ? trayPanel.opened : panel.opened;
    const wasVisible = trayPanel.visible || Object.values(panels).some(item => item.visible);
    dismissPanels();
    if (wasOpen) return;
    Settings.State.close();
    bar.popup = "";
    Notifications.State.closePanel();
    if (wasVisible) {
      pendingPanel = name;
      panelSwitchDelay.restart();
    } else if (isTray) {
      trayPanel.opened = true;
    } else {
      panel.open();
    }
  }

  function panelXFor(panel, alignLeftInHorizontal) {
    if (Settings.State.topBarVisible)
      return alignLeftInHorizontal ? 10 : Math.max(10, root.width - panel.width - 10);
    return Settings.State.sidebarPosition === "left"
        ? Theme.sidebarOuterMargin + bar.cardWidth + Theme.sidebarCardGap
        : Math.max(10, root.width - Theme.sidebarOuterMargin - bar.cardWidth - Theme.sidebarCardGap - panel.width);
  }

  function panelYFor(panel, extraBottomOffset) {
    if (Settings.State.topBarVisible)
      return Settings.State.topBarPosition === "top" ? 44 : Math.max(10, root.height - panel.height - 44);
    return Math.max(10, root.height - panel.height - Theme.sidebarOuterMargin - (extraBottomOffset || 0));
  }

  Connections {
    target: Settings.State
    function onOpening() { root.dismissPanels(); }
  }

  Connections {
    target: Bluetooth.State
    function onPanelCommand(command, outputName) {
      if (Displays.sidebarFor(outputName) !== (root.screen ? root.screen.name : "")) return;
      if (command === "close") bluetoothPanel.closeAll();
      else if (command === "toggle" || !bluetoothPanel.opened) root.togglePanel("bluetooth");
    }
  }

  MouseArea {
    anchors.fill: parent
    z: 1
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: root.dismissPanels()
  }

  Wifi.Panel {
    id: wifiPanel
    x: root.panelXFor(wifiPanel, false)
    y: root.panelYFor(wifiPanel, 0)
    z: 10
  }

  Audio.Panel {
    id: audioPanel
    x: root.panelXFor(audioPanel, true)
    y: root.panelYFor(audioPanel, 0)
    z: 10
  }

  Bluetooth.Panel {
    id: bluetoothPanel
    x: root.panelXFor(bluetoothPanel, false)
    y: root.panelYFor(bluetoothPanel, 0)
    z: 10
  }

  TrayPanel {
    id: trayPanel
    hostWindow: root
    x: root.panelXFor(trayPanel, false)
    y: root.panelYFor(trayPanel, Settings.State.sidebarVisible ? (bar.controlsHeight + Theme.sidebarCardGap) : 0)
    z: 10
    onCloseRequested: trayPanel.opened = false
    onBlurChanged: hostBlur.changed()
  }
}
