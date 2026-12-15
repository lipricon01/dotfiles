pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import "audio" as Audio
import "battery" as Battery
import "bluetooth" as Bluetooth
import "media" as Media
import "notifications" as Notifications
import "settings" as Settings
import "wifi" as Wifi

PanelWindow {
  id: root
  required property var bar
  required property var panelHost

  screen: bar.screen
  visible: Settings.State.topBarVisible
  color: "transparent"
  implicitHeight: 34
  anchors {
    left: true
    right: true
    top: Settings.State.topBarPosition === "top"
    bottom: Settings.State.topBarPosition === "bottom"
  }
  margins {
    top: Settings.State.topBarPosition === "top" ? 4 : 0
    bottom: Settings.State.topBarPosition === "bottom" ? 4 : 0
    left: 10
    right: 10
  }
  exclusiveZone: visible ? 38 : 0
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "pond-topbar-" + (screen ? screen.name : "unknown")
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  property bool darkText: false
  readonly property color fg: darkText ? "#161821" : "#f2effa"
  readonly property color dimFg: Qt.alpha(fg, 0.55)
  readonly property string monoFont: "JetBrains Mono"
  readonly property string iconFont: "Symbols Nerd Font"
  readonly property var gaugeIcons: ["󰝦", "󰪞", "󰪟", "󰪠", "󰪡", "󰪢", "󰪣", "󰪤", "󰪥"]
  readonly property string osdScript: Quickshell.env("HOME") + "/.config/hypr/scripts/osd.sh"

  property int cpuPercent: 0
  property int ramPercent: 0
  property real _prevCpuTotal: 0
  property real _prevCpuIdle: 0
  property bool idleInhibited: false

  function gaugeFor(pct) {
    const idx = Math.max(0, Math.min(8, Math.round((pct / 100) * 8)));
    return gaugeIcons[idx];
  }

  function runOsd(arg) {
    Quickshell.execDetached([osdScript, arg]);
  }

  readonly property var barWorkspaces: {
    const byId = ({});
    for (const w of NiriMsg.workspaces) byId[w.id] = w;
    const out = [];
    for (let i = 1; i <= 6; i++) {
      const w = byId[i];
      out.push({
        id: i,
        focused: !!(w && w.isFocused),
        hasWindows: !!(w && w.hasWindows),
        glyph: (w && w.isFocused) ? "" : (w && w.hasWindows) ? "" : ""
      });
    }
    return out;
  }

  readonly property var specialWorkspaces: {
    const byId = ({});
    for (const w of NiriMsg.workspaces) byId[w.id] = w;
    const out = [];
    if (byId[-99]) {
      out.push({ id: -99, focused: !!byId[-99].isFocused, glyph: "✦" });
    }
    if (byId[-98]) {
      out.push({ id: -98, focused: !!byId[-98].isFocused, glyph: "✧" });
    }
    return out;
  }

  readonly property bool btConnected: Bluetooth.State.devices.some(d => d.connected)
  readonly property bool micMuted: !!(Audio.State.source && Audio.State.source.audio && Audio.State.source.audio.muted)

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
    enabled: root.visible
  }

  Process {
    id: sysPoller
    command: ["sh", "-c", "head -n1 /proc/stat; awk '/MemTotal|MemAvailable/ {print $2}' /proc/meminfo; pgrep -x hypridle >/dev/null && echo 1 || echo 0"]
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n");
        if (lines.length < 4) return;
        const parts = lines[0].trim().split(/\s+/).slice(1).map(Number);
        if (parts.length >= 4) {
          const idle = parts[3] + (parts[4] || 0);
          const total = parts.reduce((a, b) => a + b, 0);
          if (root._prevCpuTotal > 0 && total > root._prevCpuTotal) {
            const dt = total - root._prevCpuTotal;
            const di = idle - root._prevCpuIdle;
            root.cpuPercent = Math.max(0, Math.min(100, Math.round(100 * (dt - di) / dt)));
          }
          root._prevCpuTotal = total;
          root._prevCpuIdle = idle;
        }
        const memTotal = Number(lines[1]);
        const memAvail = Number(lines[2]);
        if (memTotal > 0)
          root.ramPercent = Math.max(0, Math.min(100, Math.round(100 * (memTotal - memAvail) / memTotal)));
        root.idleInhibited = lines[3].trim() === "0";
      }
    }
  }

  Timer {
    interval: 2000
    repeat: true
    running: root.visible
    triggeredOnStart: true
    onTriggered: if (!sysPoller.running) sysPoller.running = true
  }

  // Left modules
  Row {
    anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
    spacing: 10

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 8
      Repeater {
        model: root.barWorkspaces
        delegate: Item {
          id: wsBtn
          required property var modelData
          width: wsText.implicitWidth
          height: 20
          anchors.verticalCenter: parent.verticalCenter
          Text {
            id: wsText
            anchors.centerIn: parent
            text: wsBtn.modelData.glyph
            color: wsBtn.modelData.focused ? root.fg : (wsBtn.modelData.hasWindows ? Qt.alpha(root.fg, 0.85) : root.dimFg)
            font.family: root.iconFont
            font.pixelSize: 13
          }
          MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: NiriMsg.focusWorkspace(wsBtn.modelData.id)
          }
        }
      }
    }

    Text {
      visible: root.specialWorkspaces.length > 0
      anchors.verticalCenter: parent.verticalCenter
      text: "|"
      color: Qt.alpha(root.fg, 0.25)
      font.family: root.monoFont
      font.pixelSize: 12
    }

    Row {
      visible: root.specialWorkspaces.length > 0
      anchors.verticalCenter: parent.verticalCenter
      spacing: 7
      Repeater {
        model: root.specialWorkspaces
        delegate: Item {
          id: spBtn
          required property var modelData
          width: spText.implicitWidth
          height: 20
          anchors.verticalCenter: parent.verticalCenter
          Text {
            id: spText
            anchors.centerIn: parent
            text: spBtn.modelData.glyph
            color: spBtn.modelData.focused ? root.fg : Qt.alpha(root.fg, 0.85)
            font.family: root.monoFont
            font.pixelSize: 14
            verticalAlignment: Text.AlignVCenter
          }
          MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: NiriMsg.focusWorkspace(spBtn.modelData.id)
          }
        }
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "|"
      color: Qt.alpha(root.fg, 0.25)
      font.family: root.monoFont
      font.pixelSize: 13
    }

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 4
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "CPU"
        color: root.fg
        font.family: root.monoFont
        font.pixelSize: 13
        font.bold: true
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.gaugeFor(root.cpuPercent)
        color: root.fg
        font.family: root.iconFont
        font.pixelSize: 14
      }
    }

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 4
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "RAM"
        color: root.fg
        font.family: root.monoFont
        font.pixelSize: 13
        font.bold: true
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.gaugeFor(root.ramPercent)
        color: root.fg
        font.family: root.iconFont
        font.pixelSize: 14
      }
    }

    Item {
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: volRow.implicitWidth
      implicitHeight: Math.max(20, volRow.implicitHeight)
      Row {
        id: volRow
        anchors.centerIn: parent
        spacing: 4
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "VOL"
          color: Audio.State.outputMuted ? root.dimFg : root.fg
          font.family: root.monoFont
          font.pixelSize: 13
          font.bold: true
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Audio.State.outputMuted ? "󰖁" : root.gaugeFor(Math.round(Audio.State.outputVolume * 100))
          color: Audio.State.outputMuted ? root.dimFg : root.fg
          font.family: root.iconFont
          font.pixelSize: 14
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) root.runOsd("vol-mute");
          else root.panelHost.togglePanel("audio");
        }
        onWheel: wheel => {
          root.runOsd(wheel.angleDelta.y > 0 ? "vol-up" : "vol-down");
        }
      }
    }
  }

  // Center modules: notification bell + clock
  Row {
    anchors.centerIn: parent
    spacing: 10

    Item {
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: bellRow.implicitWidth
      implicitHeight: Math.max(20, bellRow.implicitHeight)
      Row {
        id: bellRow
        anchors.centerIn: parent
        spacing: 4
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Notifications.State.dnd
              ? "󰂛"
              : (Notifications.State.notificationCount > 0 ? "󰂚" : "󰂜")
          color: Notifications.State.dnd ? root.dimFg : root.fg
          font.family: root.iconFont
          font.pixelSize: 14
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: Notifications.State.notificationCount > 0 && !Notifications.State.dnd
          text: String(Notifications.State.notificationCount)
          color: root.fg
          font.family: root.monoFont
          font.pixelSize: 11
          font.bold: true
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) Notifications.State.toggleDnd();
          else if (mouse.button === Qt.MiddleButton) Notifications.State.clearAll();
          else {
            root.panelHost.dismissPanels();
            root.bar.popup = "";
            Notifications.State.togglePanel(root.screen ? root.screen.name : "", true);
          }
        }
      }
    }

    Item {
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: clockRow.implicitWidth
      implicitHeight: Math.max(20, clockRow.implicitHeight)
      Row {
        id: clockRow
        anchors.centerIn: parent
        spacing: 6
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Qt.formatDateTime(clock.date, "ddd, dd MMMM")
          color: root.fg
          font.family: root.monoFont
          font.pixelSize: 13
          font.bold: true
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: ""
          color: root.fg
          font.family: root.iconFont
          font.pixelSize: 13
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Qt.formatDateTime(clock.date, "HH:mm")
          color: root.fg
          font.family: root.monoFont
          font.pixelSize: 13
          font.bold: true
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) root.darkText = !root.darkText;
          else if (mouse.button === Qt.MiddleButton) Notifications.State.clearAll();
          else root.bar.togglePopup("calendar");
        }
      }
    }
  }

  // Right modules
  Row {
    anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
    spacing: 12

    Item {
      visible: SystemTray.items.values.length > 0
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: trayRow.implicitWidth
      implicitHeight: Math.max(20, trayRow.implicitHeight)
      Row {
        id: trayRow
        anchors.centerIn: parent
        spacing: 4
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "󰀻"
          color: root.panelHost.trayOpen ? "#ffffff" : root.fg
          font.family: root.iconFont
          font.pixelSize: 14
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: String(SystemTray.items.values.length)
          color: root.dimFg
          font.family: root.monoFont
          font.pixelSize: 11
          font.bold: true
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.panelHost.togglePanel("tray")
      }
    }

    Item {
      visible: Media.State.hasPlayer
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: mediaRow.implicitWidth
      implicitHeight: Math.max(20, mediaRow.implicitHeight)
      Row {
        id: mediaRow
        anchors.centerIn: parent
        spacing: 5
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Media.State.isPlaying ? "" : ""
          color: root.fg
          font.family: root.iconFont
          font.pixelSize: 11
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Media.State.title
          elide: Text.ElideRight
          width: Math.min(implicitWidth, 150)
          color: root.fg
          font.family: root.monoFont
          font.pixelSize: 12
          font.bold: true
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) Media.State.next();
          else Media.State.playPause();
        }
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: NiriMsg.activeLayout
      color: root.fg
      font.family: root.monoFont
      font.pixelSize: 13
      font.bold: true
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "|"
      color: Qt.alpha(root.fg, 0.25)
      font.family: root.monoFont
      font.pixelSize: 13
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "󰃠"
      color: root.fg
      font.family: root.iconFont
      font.pixelSize: 14
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onWheel: wheel => root.runOsd(wheel.angleDelta.y > 0 ? "bri-up" : "bri-down")
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.idleInhibited ? "󰅶" : "󰒲"
      color: root.idleInhibited ? root.fg : root.dimFg
      font.family: root.iconFont
      font.pixelSize: 14
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (root.idleInhibited) {
            Quickshell.execDetached([
              "sh", "-c",
              "cfg=\"$HOME/.config/hypr/hypridle-$(cat /etc/hostname 2>/dev/null).conf\"; [ -f \"$cfg\" ] && exec hypridle -c \"$cfg\" || exec hypridle"
            ]);
          } else {
            Quickshell.execDetached(["pkill", "-x", "hypridle"]);
          }
          root.idleInhibited = !root.idleInhibited;
        }
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: !Bluetooth.State.enabled ? "󰂲" : (root.btConnected ? "󰂱" : "")
      color: Bluetooth.State.enabled ? root.fg : root.dimFg
      font.family: root.iconFont
      font.pixelSize: 14
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.panelHost.togglePanel("bluetooth")
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: Wifi.State.wiredConnected ? "󰌗" : (Wifi.State.wifiConnected ? "󰤨" : "󰤮")
      color: (Wifi.State.wiredConnected || Wifi.State.wifiConnected) ? root.fg : root.dimFg
      font.family: root.iconFont
      font.pixelSize: 14
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.panelHost.togglePanel("wifi")
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.micMuted ? "󰍭" : "󰍬"
      color: root.micMuted ? root.dimFg : root.fg
      font.family: root.iconFont
      font.pixelSize: 14
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.runOsd("mic-mute")
      }
    }

    Item {
      visible: Battery.State.present
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: batRow.implicitWidth
      implicitHeight: Math.max(20, batRow.implicitHeight)
      Row {
        id: batRow
        anchors.centerIn: parent
        spacing: 4
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Battery.State.level + "%"
          color: Battery.State.low ? Battery.State.lowColor : root.fg
          font.family: root.monoFont
          font.pixelSize: 13
          font.bold: true
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Battery.State.charging ? "󰂄" : "󰁹"
          color: Battery.State.low ? Battery.State.lowColor : root.fg
          font.family: root.iconFont
          font.pixelSize: 14
        }
      }
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.bar.togglePopup("battery")
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "⚙"
      color: Settings.State.opened ? "#ffffff" : root.fg
      font.family: root.iconFont
      font.pixelSize: 15
      MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) Settings.State.setBarMode("vertical");
          else Settings.State.toggle(root.screen ? root.screen.name : "");
        }
      }
    }
  }
}
