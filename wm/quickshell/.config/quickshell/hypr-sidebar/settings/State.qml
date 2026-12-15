pragma Singleton

import QtQuick
import "." as Settings
import "../bluetooth" as Bluetooth
import ".." as Shell
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property bool opened: false
  property string barMode: "horizontal"
  property string topBarPosition: "top"
  property string sidebarPosition: "left"
  property bool scrollOverviewEnabled: true
  property string windowLayout: "dwindle"
  readonly property bool sidebarVisible: barMode === "vertical"
  readonly property bool topBarVisible: barMode === "horizontal"
  readonly property bool waybarEnabled: topBarVisible && topBarPosition === "top"
  property string page: ""
  property var pageHistory: []
  property string outputName: ""
  signal opening
  property string pendingSessionAction: ""

  readonly property var sessionActions: [
    "lock", "logout", "reboot", "shutdown"
  ]
  readonly property var pages: [
    "appearance", "wallpaper", "information", "manual", "display", "arrange", "system", "mouse", "keybinds", "password", "lock", "keyboard", "time", "timezone"
  ]
  signal toast(string text)

  FileView {
    id: barsFile
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/hypr-sidebar/bars.json"
    printErrors: false
    onLoaded: {
      try {
        const d = JSON.parse(text());
        if (d.mode === "horizontal" || d.mode === "vertical") root.barMode = d.mode;
        else if (typeof d.sidebar === "boolean" || typeof d.waybar === "boolean")
          root.barMode = (d.sidebar && !d.waybar) ? "vertical" : "horizontal";
        if (d.topPos === "top" || d.topPos === "bottom") root.topBarPosition = d.topPos;
        if (d.sidePos === "left" || d.sidePos === "right") root.sidebarPosition = d.sidePos;
        if (typeof d.scrollOverview === "boolean") root.scrollOverviewEnabled = d.scrollOverview;
        if (d.layout === "dwindle" || d.layout === "scrolling") root.windowLayout = d.layout;
      } catch (e) {}
    }
  }

  function saveBars() {
    barsFile.setText(JSON.stringify({
      mode: barMode, topPos: topBarPosition, sidePos: sidebarPosition,
      scrollOverview: scrollOverviewEnabled, layout: windowLayout
    }, null, 2) + "\n");
  }

  function setWindowLayout(l) {
    windowLayout = l === "scrolling" ? "scrolling" : "dwindle";
    saveBars();
    Quickshell.execDetached(["hyprctl", "reload"]);
  }

  function setScrollOverviewEnabled(v) {
    scrollOverviewEnabled = !!v;
    saveBars();
    const so = Quickshell.env("HOME") + "/.local/lib/hyprland/plugins/scrolloverview.so";
    if (scrollOverviewEnabled) {
      Quickshell.execDetached(["sh", "-c", "[ -f \"$1\" ] && hyprctl plugin load \"$1\" && hyprctl reload", "sh", so]);
    } else {
      Quickshell.execDetached(["hyprctl", "plugin", "unload", so]);
    }
  }

  function setBarMode(m) {
    barMode = m === "vertical" ? "vertical" : "horizontal";
    saveBars();
  }

  function setTopBarPosition(p) {
    topBarPosition = p === "bottom" ? "bottom" : "top";
    saveBars();
  }

  function setSidebarPosition(p) {
    sidebarPosition = p === "right" ? "right" : "left";
    saveBars();
  }

  function setSidebarVisible(v) {
    setBarMode(v ? "vertical" : "horizontal");
  }

  Timer {
    id: sessionActionDelay
    interval: Settings.Style.closeDuration
    onTriggered: {
      const action = root.pendingSessionAction;
      root.pendingSessionAction = "";
      if (action === "")
        return;
      Quickshell.execDetached([
        "python3", Quickshell.shellDir + "/settings/session.py", action
      ]);
    }
  }

  function open(requestedOutputName, initialPage = "") {
    sessionActionDelay.stop();
    pendingSessionAction = "";
    outputName = requestedOutputName || focusedOutputName();
    pageHistory = [];
    page = initialPage;
    opening();
    opened = true;
  }

  function close() {
    opened = false;
  }

  function openPage(name) {
    if (pages.indexOf(name) < 0) return;
    pageHistory = pageHistory.concat(page);
    page = name;
  }

  function back() {
    if (!pageHistory.length) { close(); return; }
    page = pageHistory[pageHistory.length - 1];
    pageHistory = pageHistory.slice(0, -1);
  }

  function toggle(requestedOutputName) {
    const targetOutput = requestedOutputName || focusedOutputName();
    if (opened && outputName === targetOutput)
      close();
    else
      open(targetOutput);
  }

  function requestSessionAction(action) {
    if (sessionActions.indexOf(action) < 0)
      return;
    pendingSessionAction = action;
    opened = false;
    sessionActionDelay.restart();
  }

  function openBluetooth() {
    const targetOutput = outputName || focusedOutputName();
    close();
    Bluetooth.State.requestPanel("open", targetOutput);
  }

  function focusedOutputName() {
    if (Shell.NiriMsg.focusedOutputName !== "")
      return Shell.NiriMsg.focusedOutputName;
    return Quickshell.screens.length ? Quickshell.screens[0].name : "";
  }
}
