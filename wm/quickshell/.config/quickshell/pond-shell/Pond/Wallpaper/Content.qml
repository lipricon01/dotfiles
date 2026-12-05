import QtQuick
import Quickshell
import Quickshell.Io
import Pond.Daylight

Rectangle {
  id: root
  property bool custom: false
  property bool dimmed: false
  property url imageSource: ""
  property alias now: sky.now
  property alias live: sky.live
  property int activeSlot: 0
  property int pendingSlot: -1
  property bool initialized: false
  property real yAlign: 0.5

  color: "#0b101c"
  clip: true
  layer.enabled: root.dimmed
  layer.format: ShaderEffectSource.RGBA16F
  // Dither the scrim over custom wallpapers; the sky already includes noise.
  layer.effect: root.custom ? dither : null

  FileView {
    path: Quickshell.env("HOME") + "/.config/pond-interface/wallpaper-align"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      const v = parseFloat(text().trim())
      if (!isNaN(v)) root.yAlign = Math.max(0, Math.min(1, v))
    }
  }

  Component {
    id: dither
    ShaderEffect { fragmentShader: Qt.resolvedUrl("dither.frag.qsb") }
  }

  component SlotImage: Image {
    id: slot
    required property int slotIndex
    property bool animate: false
    readonly property real fitHeight: implicitWidth > 0
        ? Math.max(root.height, root.width * (implicitHeight / implicitWidth))
        : root.height
    x: 0
    y: -(fitHeight - root.height) * root.yAlign
    width: root.width
    height: fitHeight
    sourceSize.width: Math.ceil(root.width * Screen.devicePixelRatio)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    opacity: 0
    scale: 1.0
    transformOrigin: Item.Center

    Behavior on opacity {
      enabled: slot.animate
      NumberAnimation {
        duration: 450
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
      }
    }
    Behavior on scale {
      enabled: slot.animate
      NumberAnimation {
        duration: 500
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
      }
    }

    onStatusChanged: {
      if (status === Image.Ready && root.custom && source == root.imageSource && root.pendingSlot === slotIndex) {
        root.commitSlot(slotIndex)
      }
    }
    onOpacityChanged: {
      if (opacity === 1 && root.activeSlot === slotIndex) {
        var other = slotIndex === 0 ? slotB : slotA
        other.animate = false
        other.opacity = 0
        other.scale = 1.0
        other.source = ""
      } else if (opacity === 0 && !root.custom && root.pendingSlot === -1) {
        source = ""
      }
    }
  }

  function slotFor(idx) {
    return idx === 0 ? slotA : slotB
  }

  function commitSlot(idx) {
    var next = slotFor(idx)
    var prev = slotFor(1 - idx)
    root.pendingSlot = -1
    root.activeSlot = idx
    next.z = 2
    prev.z = 1
    next.animate = true
    next.opacity = 1
    next.scale = 1.0
  }

  function syncWallpaper() {
    if (!initialized) return
    if (!root.custom || root.imageSource == "") {
      pendingSlot = -1
      slotA.animate = true
      slotA.opacity = 0
      slotB.animate = true
      slotB.opacity = 0
      return
    }

    var current = slotFor(activeSlot)
    if (current.source == root.imageSource && current.opacity > 0) {
      pendingSlot = -1
      current.animate = true
      current.opacity = 1
      current.scale = 1.0
      return
    }

    var nextIdx = 1 - activeSlot
    var next = slotFor(nextIdx)
    var prev = slotFor(activeSlot)
    pendingSlot = nextIdx
    next.z = 2
    prev.z = 1
    next.animate = false
    next.opacity = 0
    next.scale = 1.015
    next.source = root.imageSource
    if (next.status === Image.Ready) {
      commitSlot(nextIdx)
    }
  }

  Component.onCompleted: {
    initialized = true
    if (root.custom && root.imageSource != "") {
      slotA.animate = false
      slotA.z = 2
      slotA.source = root.imageSource
      slotA.opacity = 1
      slotA.scale = 1.0
    }
  }

  onCustomChanged: syncWallpaper()
  onImageSourceChanged: syncWallpaper()

  Sky {
    id: sky
    z: 0
    anchors.fill: parent
    visible: !root.custom || Math.max(slotA.opacity, slotB.opacity) < 1
  }

  SlotImage {
    id: slotA
    objectName: "wallpaperImage"
    slotIndex: 0
  }

  SlotImage {
    id: slotB
    slotIndex: 1
  }

  Rectangle {
    z: 10
    visible: root.dimmed
    width: parent.width * 788 / 1728
    height: parent.height
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.4) }
      GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0) }
    }
  }
}
