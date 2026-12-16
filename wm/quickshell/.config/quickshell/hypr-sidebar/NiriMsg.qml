pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var workspaces: []
  property var keyboardLayouts: ["English (US)", "Russian"]
  property int keyboardLayoutIndex: 0
  property string activeLayout: "EN"
  property string activeLayoutFull: "English (US)"
  signal keyboardLayoutSwitched
  signal osdLayoutSwitched(string layoutName)
  property bool overviewOpen: false
  property var dragOrigin: null
  property var _pendingMove: null
  property var _windows: ({})
  property var _appInfoCache: ({})
  property var _idByAddr: ({})
  property var _addrById: ({})
  property int _nextWinId: 1
  property ListModel workspaceRows: ListModel {}

  readonly property string focusedOutputName: {
    for (const workspace of workspaces) {
      if (workspace.isFocused)
        return String(workspace.output || "");
    }
    return "";
  }

  function _winNumId(addr) {
    if (!addr || addr === "0x0" || addr === "0x") return -1;
    if (_idByAddr[addr] === undefined) {
      const id = _nextWinId++;
      _idByAddr[addr] = id;
      _addrById[id] = addr;
    }
    return _idByAddr[addr];
  }

  function _specialName(id) {
    return id === -99 ? "magic" : id === -98 ? "extra" : "";
  }

  function _specialLabel(id) {
    return id === -99 ? "✦" : id === -98 ? "✧" : "";
  }

  function _specialId(wsObj) {
    const n = wsObj && wsObj.name ? String(wsObj.name) : "";
    if (n === "special:magic") return -99;
    if (n === "special:extra") return -98;
    return (wsObj && wsObj.id > 0) ? wsObj.id : 0;
  }

  function focusWindow(id) {
    const addr = _addrById[id];
    if (!addr) return;
    Quickshell.execDetached([
      "hyprctl", "--batch",
      'dispatch hl.dsp.focus({ window = "address:' + addr + '" }) ; dispatch hl.dsp.window.alter_zorder({ mode = "top", window = "address:' + addr + '" })'
    ]);
    refreshDebounce.restart();
  }

  function focusWorkspace(id) {
    const sp = _specialName(Number(id));
    if (sp)
      Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.workspace.toggle_special("' + sp + '")']);
    else
      Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + Number(id) + " })"]);
    refreshDebounce.restart();
  }

  function openLauncher(workspaceId) {
    const workspace = workspaces.find(w => w.id === workspaceId);
    if (workspace && !workspace.isFocused)
      Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + Number(workspaceId) + " })"]);
    Quickshell.execDetached(["vicinae", "open"]);
    refreshDebounce.restart();
  }

  function moveWindow(id, workspaceId, slot, done) {
    const addr = _addrById[id];
    if (!addr || !workspaces.some(w => w.id === workspaceId)) {
      if (done) Qt.callLater(() => done(false));
      return false;
    }
    _pendingMove = { id: id, workspaceId: workspaceId, slot: slot };
    if (done) Qt.callLater(() => done(true));
    return true;
  }

  function moveWorkspace(id, targetId, done) {
    if (done) Qt.callLater(() => done(false));
    return false;
  }

  function windowExists(id) { return _windows[id] !== undefined; }
  function showWindowOverview(id, done) {
    if (!_windows[id]) return false;
    dragOrigin = _windows[id];
    _pendingMove = null;
    if (done) Qt.callLater(() => done(true));
    return true;
  }
  function finishWindowDrag(restore, done) {
    const move = !restore ? _pendingMove : null;
    const orig = dragOrigin;
    dragOrigin = null;
    _pendingMove = null;
    if (move && _addrById[move.id]) {
      const addr = _addrById[move.id];
      if (orig && orig.workspaceId !== move.workspaceId) {
        const sp = _specialName(Number(move.workspaceId));
        const targetWs = sp ? ('"special:' + sp + '"') : String(Number(move.workspaceId));
        Quickshell.execDetached([
          "hyprctl", "dispatch",
          'hl.dsp.window.move({ workspace = ' + targetWs + ', window = "address:' + addr + '", silent = true })'
        ]);
      } else if (orig) {
        const wsWins = Object.values(_windows).filter(w => w.workspaceId === move.workspaceId).sort(_compareWindows);
        const oldSlot = wsWins.findIndex(w => w.id === move.id);
        const diff = oldSlot >= 0 ? (move.slot - oldSlot) : 0;
        if (diff !== 0) {
          const dir = diff > 0 ? "r" : "l";
          const cmds = ['hyprctl dispatch \'hl.dsp.focus({ window = "address:' + addr + '" })\''];
          for (let k = 0; k < Math.abs(diff); k++)
            cmds.push('hyprctl dispatch \'hl.dsp.window.swap({ direction = "' + dir + '" })\'');
          Quickshell.execDetached(["sh", "-c", cmds.join(" && ")]);
        }
      }
    }
    refreshDebounce.restart();
    if (done) Qt.callLater(() => done(true));
    return true;
  }

  function appMatches(appId, appName, desktopEntry) {
    function normalize(value) {
      return String(value || "").toLowerCase().replace(/\.desktop$/, "").replace(/[^a-z0-9]+/g, "");
    }
    const wanted = desktopEntry || appName;
    if (!appId || !wanted) return false;
    const entry = DesktopEntries.heuristicLookup(appId);
    const target = DesktopEntries.heuristicLookup(wanted);
    if (entry && target) return entry.id === target.id;
    return [appId, entry?.id, entry?.name].some(value => normalize(value) === normalize(wanted));
  }

  function focusApp(appName, desktopEntry) {
    const window = Object.values(_windows).find(w => appMatches(w.appId, appName, desktopEntry));
    if (window) focusWindow(window.id);
    return !!window;
  }

  function _appInfo(appId) {
    if (!appId) return { iconName: "", iconSource: "" };
    if (_appInfoCache[appId]) return _appInfoCache[appId];
    const entry = DesktopEntries.heuristicLookup(appId);
    const iconName = entry ? (entry.icon || "") : "";
    const iconSource = iconName ? (Quickshell.iconPath(iconName, true) || "") : "";
    const info = { iconName: iconName, iconSource: iconSource };
    if (iconSource) _appInfoCache[appId] = info;
    return info;
  }

  function _compareWindows(a, b) {
    if (a.isFloating !== b.isFloating) return a.isFloating ? 1 : -1;
    if (a.x !== b.x) return a.x - b.x;
    if (a.y !== b.y) return a.y - b.y;
    return a.id - b.id;
  }

  function _applyState(state) {
    if (dragOrigin !== null) return;
    const monitors = state.monitors || [];
    const rawWorkspaces = state.workspaces || [];
    const rawClients = (state.clients || []).filter(c => c.mapped !== false && c.workspace && _specialId(c.workspace) !== 0);
    const activeWsId = state.activews ? state.activews.id : -1;
    const activeWinAddr = state.activewin ? state.activewin.address : "";

    const activeByMonitor = {};
    const activeSpecialByMonitor = {};
    let focusedMonitor = "";
    for (const m of monitors) {
      if (m.activeWorkspace) activeByMonitor[m.name] = m.activeWorkspace.id;
      if (m.specialWorkspace && m.specialWorkspace.name) activeSpecialByMonitor[m.name] = m.specialWorkspace.name;
      if (m.focused) focusedMonitor = m.name;
    }

    const nextWindows = {};
    const occupied = {};
    for (const c of rawClients) {
      const id = _winNumId(c.address);
      if (id < 0) continue;
      const wsId = _specialId(c.workspace);
      if (!wsId) continue;
      occupied[wsId] = true;
      nextWindows[id] = {
        id: id,
        appId: c.class || c.initialClass || "",
        pid: c.pid || 0,
        workspaceId: wsId,
        isFloating: !!c.floating,
        x: (c.at && c.at.length > 0) ? c.at[0] : 0,
        y: (c.at && c.at.length > 1) ? c.at[1] : 0
      };
    }
    _windows = nextWindows;

    const wsMap = {};
    for (const w of rawWorkspaces) {
      const wsId = _specialId(w);
      if (!wsId) continue;
      const isSpecial = wsId < 0;
      if (isSpecial && !occupied[wsId]) continue;
      const mon = w.monitor || focusedMonitor || "";
      wsMap[wsId] = {
        id: wsId,
        idx: wsId === -99 ? 1001 : wsId === -98 ? 1002 : wsId,
        name: w.name || String(wsId),
        label: _specialLabel(wsId),
        output: mon,
        isActive: isSpecial ? (activeSpecialByMonitor[mon] === w.name) : (activeByMonitor[mon] === wsId),
        isFocused: isSpecial ? (activeSpecialByMonitor[focusedMonitor] === w.name) : (wsId === activeWsId),
        activeWindowId: (isSpecial || wsId === activeWsId) ? _winNumId(activeWinAddr) : _winNumId(w.lastwindow),
        hasWindows: !!occupied[wsId]
      };
    }

    // Ensure a virtual creation workspace slot exists above the highest occupied normal workspace.
    const out = focusedMonitor || (monitors[0] ? monitors[0].name : "");
    let maxWsId = 0;
    for (const idStr in wsMap) {
      const numId = Number(idStr);
      if (numId > 0) maxWsId = Math.max(maxWsId, numId);
    }
    const nextWsId = maxWsId + 1;
    if (!wsMap[nextWsId] && out) {
      wsMap[nextWsId] = {
        id: nextWsId,
        idx: nextWsId,
        name: String(nextWsId),
        label: "",
        output: out,
        isActive: false,
        isFocused: false,
        activeWindowId: -1,
        hasWindows: false
      };
    }

    const wsList = Object.values(wsMap).sort((a, b) => a.idx - b.idx);
    workspaces = wsList;

    const winList = Object.values(nextWindows).sort(_compareWindows);
    const windowsByWorkspace = {};
    for (const w of winList) {
      if (!windowsByWorkspace[w.workspaceId]) windowsByWorkspace[w.workspaceId] = [];
      windowsByWorkspace[w.workspaceId].push(w);
    }

    const byOutput = {};
    for (const ws of wsList) {
      const outputName = ws.output || "";
      if (!byOutput[outputName]) byOutput[outputName] = [];
      byOutput[outputName].push(ws);
    }

    const included = {};
    const creationRows = {};
    for (const outputName in byOutput) {
      const outputWorkspaces = byOutput[outputName];
      let anchorIndex = 0;
      let selectedEmpty = null;
      for (const ws of outputWorkspaces) {
        if (ws.hasWindows || ws.isActive || ws.isFocused)
          anchorIndex = Math.max(anchorIndex, ws.idx);
        if (ws.hasWindows || ws.isActive || ws.isFocused)
          included[ws.id] = true;
        if (!ws.hasWindows && (ws.isActive || ws.isFocused) && (!selectedEmpty || ws.isFocused))
          selectedEmpty = ws;
      }
      let creationWorkspace = selectedEmpty;
      if (!creationWorkspace) {
        for (const ws of outputWorkspaces) {
          if (!ws.hasWindows && ws.idx > anchorIndex && (!creationWorkspace || ws.idx < creationWorkspace.idx))
            creationWorkspace = ws;
        }
      }
      if (creationWorkspace) {
        included[creationWorkspace.id] = true;
        creationRows[creationWorkspace.id] = true;
      }
    }

    const rows = [];
    const rowOrdinals = {};
    const workspaceNumbers = {};
    for (const ws of wsList) {
      if (!included[ws.id]) continue;
      const wsWindows = windowsByWorkspace[ws.id] || [];
      const windowRecords = [];
      for (const w of wsWindows) {
        const info = _appInfo(w.appId);
        windowRecords.push({
          winId: w.id,
          iconName: info.iconName,
          iconSource: info.iconSource,
          dotState: "",
          loaderVariant: w.id % 4 + 1
        });
      }
      const outputName = ws.output || "";
      const rowOrdinal = rowOrdinals[outputName] || 0;
      rowOrdinals[outputName] = rowOrdinal + 1;
      const creationRow = !!creationRows[ws.id];
      const numberedRow = ws.id > 0 && (!creationRow || ws.isActive || ws.isFocused);
      let workspaceNumber = 0;
      if (numberedRow) {
        workspaceNumber = ws.id;
        workspaceNumbers[outputName] = workspaceNumber;
      }
      rows.push({
        workspaceId: ws.id,
        outputName: outputName,
        isActive: !!ws.isActive,
        isCreationRow: creationRow,
        outputHasWindows: byOutput[outputName].some(workspace => workspace.hasWindows),
        activeWindowId: ws.activeWindowId ?? -1,
        windowsJson: JSON.stringify(windowRecords),
        sidebarRowOrdinal: rowOrdinal,
        sidebarWorkspaceNumber: workspaceNumber,
        workspaceLabel: ws.label || ""
      });
    }
    _syncModel(workspaceRows, rows, "workspaceId");
  }

  function _syncModel(model, desired, identityKey) {
    for (let i = 0; i < desired.length; i++) {
      const d = desired[i];
      let j = -1;
      for (let s = i; s < model.count; s++) {
        if (model.get(s)[identityKey] === d[identityKey]) { j = s; break; }
      }
      if (j === -1) {
        model.insert(i, d);
        continue;
      }
      if (j !== i) model.move(j, i, 1);
      const cur = model.get(i);
      for (const key of Object.keys(d))
        if (cur[key] !== d[key])
          model.setProperty(i, key, d[key]);
    }
    while (model.count > desired.length)
      model.remove(model.count - 1);
  }

  function _refresh() {
    if (!poller.running) poller.running = true;
    else refreshDebounce.restart();
  }

  Timer {
    id: refreshDebounce
    interval: 20
    onTriggered: root._refresh()
  }

  function _shortLayout(full) {
    const lower = String(full || "").toLowerCase();
    if (lower.includes("english")) return "EN";
    if (lower.includes("russian")) return "RU";
    return String(full || "??").trim().slice(0, 2).toUpperCase() || "??";
  }

  Process {
    id: layoutInit
    command: [
      "sh", "-c",
      "hyprctl -j devices | python3 -c 'import json,sys; d=json.load(sys.stdin); kb=[k for k in d.get(\"keyboards\",[]) if k.get(\"main\")]; print((kb[0] if kb else (d.get(\"keyboards\") or [{}])[0]).get(\"active_keymap\",\"English (US)\"))'"
    ]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        const full = text.trim();
        if (!full) return;
        root.activeLayoutFull = full;
        root.activeLayout = root._shortLayout(full);
        const idx = root.keyboardLayouts.findIndex(l => full.toLowerCase().includes(l.toLowerCase().slice(0, 4)));
        if (idx >= 0) root.keyboardLayoutIndex = idx;
      }
    }
  }

  Process {
    id: poller
    command: [
      "sh", "-c",
      "printf '{\"monitors\":%s,\"workspaces\":%s,\"clients\":%s,\"activews\":%s,\"activewin\":%s}\\n' " +
      "\"$(hyprctl -j monitors)\" \"$(hyprctl -j workspaces)\" \"$(hyprctl -j clients)\" " +
      "\"$(hyprctl -j activeworkspace)\" \"$(hyprctl -j activewindow)\""
    ]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        try { root._applyState(JSON.parse(text)); }
        catch (e) { console.warn("hypr-sidebar poller:", e); }
      }
    }
  }

  Socket {
    id: hyprEvents
    property string sig: Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || ""
    path: sig ? ((Quickshell.env("XDG_RUNTIME_DIR") || "/run/user/1000") + "/hypr/" + sig + "/.socket2.sock") : ""
    connected: sig !== ""
    onError: err => console.warn("hypr-sidebar socket2:", err)
    parser: SplitParser {
      onRead: line => {
        const idx = line.indexOf(">>");
        if (idx < 0) return;
        const ev = line.slice(0, idx);
        if (ev === "activelayout") {
          const payload = line.slice(idx + 2);
          const comma = payload.indexOf(",");
          const full = (comma >= 0 ? payload.slice(comma + 1) : payload).trim();
          if (!full) return;
          root.activeLayoutFull = full;
          root.activeLayout = root._shortLayout(full);
          const lidx = root.keyboardLayouts.findIndex(l => full.toLowerCase().includes(l.toLowerCase().slice(0, 4)));
          if (lidx >= 0) root.keyboardLayoutIndex = lidx;
          root.osdLayoutSwitched(full);
          return;
        }
        if (ev === "workspace" || ev === "focusedmon" || ev === "activewindow"
            || ev === "activespecial" || ev === "openwindow" || ev === "closewindow"
            || ev === "movewindow" || ev === "createworkspace" || ev === "destroyworkspace"
            || ev === "changefloatingmode" || ev === "fullscreen") {
          refreshDebounce.restart();
        }
      }
    }
  }
}
