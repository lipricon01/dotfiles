pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Item {
  id: root
  property bool opened: false
  required property var hostWindow
  readonly property var items: SystemTray.items
  readonly property int count: SystemTray.items.values.length
  readonly property Region blurRegion: Region {
    item: root.visible ? surface : null
    radius: surface.radius
  }
  signal closeRequested
  signal blurChanged

  visible: opened && count > 0
  onVisibleChanged: blurChanged()
  width: 224
  height: Math.min(320, 16 + count * 36)

  Shadow {
    anchors.fill: surface
    cornerRadius: surface.radius
    shadows: PanelStyle.frontShadows
  }

  PanelBackground {
    id: surface
    anchors.fill: parent
  }

  ListView {
    anchors.fill: parent
    anchors.margins: 8
    clip: true
    spacing: 2
    model: root.items
    delegate: Rectangle {
      id: row
      required property SystemTrayItem modelData
      width: ListView.view.width
      height: 34
      radius: 10
      color: rowMouse.containsMouse ? PanelStyle.rowHover : "transparent"

      QsMenuAnchor {
        id: menuAnchor
        menu: row.modelData.menu
        anchor.window: root.hostWindow
        anchor.item: row
        anchor.edges: Edges.Right
        anchor.gravity: Edges.Right
      }

      Row {
        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
        spacing: 10

        Image {
          anchors.verticalCenter: parent.verticalCenter
          width: 18
          height: 18
          source: row.modelData.icon
          sourceSize: Qt.size(36, 36)
          fillMode: Image.PreserveAspectFit
          smooth: true
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - 28
          text: row.modelData.title || row.modelData.tooltipTitle || "Background App"
          elide: Text.ElideRight
          color: Theme.colors.text
          font.family: Theme.fontFamily
          font.pixelSize: 13
          font.weight: Font.Medium
        }
      }

      MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
          if (mouse.button === Qt.RightButton) {
            if (row.modelData.hasMenu) menuAnchor.open();
          } else if (mouse.button === Qt.MiddleButton) {
            row.modelData.secondaryActivate();
          } else {
            if (row.modelData.onlyMenu && row.modelData.hasMenu) menuAnchor.open();
            else {
              row.modelData.activate();
              root.closeRequested();
            }
          }
        }
      }
    }
  }
}
