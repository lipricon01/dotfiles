//@ pragma UseQApplication
//@ pragma Env QSG_RENDER_LOOP = threaded
import QtQuick
import Quickshell
import Quickshell.Io
import "battery" as Battery
import "bluetooth" as Bluetooth
import "calendar" as Calendar
import "media" as Media
import "notifications" as Notifications
import "settings" as Settings

ShellRoot {
  id: root
  property bool expanded: false

  IpcHandler {
    target: "sidebar"
    function toggle() {
      if (!Settings.State.sidebarVisible) {
        if (Settings.State.topBarVisible) return;
        Settings.State.setBarMode("vertical");
        root.expanded = true;
      } else {
        root.expanded = !root.expanded;
      }
    }
    function toggleMode() { Settings.State.setBarMode(Settings.State.barMode === "horizontal" ? "vertical" : "horizontal"); }
    function toggleVisible() { Settings.State.setBarMode(Settings.State.sidebarVisible ? "horizontal" : "vertical"); }
    function open() { Settings.State.setBarMode("vertical"); root.expanded = true; }
    function close() { root.expanded = false; }
  }

  IpcHandler {
    target: "manual"
    function open() { Settings.State.open("", "manual"); }
  }

  IpcHandler {
    target: "settings"
    function toggle() { Settings.State.toggle(); }
    function open(page: string) {
      if (page && Settings.State.pages.indexOf(page) < 0) return;
      if (Settings.State.opened && Settings.State.page === page) Settings.State.close();
      else Settings.State.open("", page);
    }
    function close() { Settings.State.close(); }
  }

  IpcHandler {
    target: "notifications"
    function toggle() { Notifications.State.togglePanel("", false); }
    function toggleTop() { Notifications.State.togglePanel("", true); }
    function toggleDnd() { Notifications.State.toggleDnd(); }
    function setDnd(enabled: bool) { Notifications.State.setDnd(enabled); }
    function clear() { Notifications.State.clearAll(); }
  }

  IpcHandler {
    target: "bluetooth"
    function toggle() { Bluetooth.State.panelCommand("toggle", NiriMsg.focusedOutputName); }
    function close() { Bluetooth.State.panelCommand("close", NiriMsg.focusedOutputName); }
  }

  IpcHandler {
    target: "media"
    function playPause() { Media.State.shortcut("playPause"); }
    function next() { Media.State.shortcut("next"); }
    function previous() { Media.State.shortcut("previous"); }
  }

  Variants {
    model: Quickshell.screens
    delegate: Scope {
      required property var modelData
      Settings.Window { menuScreen: modelData }
    }
  }

  Variants {
    model: Displays.sidebars
    delegate: Scope {
      required property var modelData
      Sidebar {
        id: sidebar
        visible: Settings.State.sidebarVisible
        panelHost: panelHost
        screen: Quickshell.screens.find(s => s.name === modelData) ?? null
        expanded: root.expanded
        onToggleRequested: root.expanded = !root.expanded
      }
      TopBar { bar: sidebar; panelHost: panelHost }
      PanelHost { id: panelHost; bar: sidebar }
      Notifications.ToastWindow { id: toast; bar: sidebar }
      Notifications.CenterWindow { bar: sidebar }
      Calendar.Window { bar: sidebar }
      Battery.Window { bar: sidebar }
      Battery.Notification { bar: sidebar; above: toast }
    }
  }

  OsdOverlay {}
}
