pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root
  readonly property var names: Quickshell.screens.map(screen => screen.name).sort()
  readonly property bool ready: names.length > 0
  readonly property string primary: names[0] ?? ""
  readonly property var order: names
  readonly property var sidebars: ready ? [primary] : []

  function number(name) { return order.indexOf(name) + 1; }
  function hasSidebar(name) { return sidebars.includes(name); }
  function sidebarFor(name) { return hasSidebar(name) ? name : sidebars[0] ?? ""; }
  function setSidebar(name, enabled) {}
}
