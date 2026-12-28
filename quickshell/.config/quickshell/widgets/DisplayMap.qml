import QtQuick
import QtQuick.Layouts
import "../data"
import "../settings"

// The enabled displays as they are arranged, to scale. Click one to select it, drag it to move it.
Rectangle {
  id: map

  property string selected: "" // display name
  signal picked(string name)

  readonly property var displays: DisplayService.enabledDisplays
  readonly property real minX: Math.min(...displays.map(d => d.x))
  readonly property real minY: Math.min(...displays.map(d => d.y))
  readonly property real totalWidth: Math.max(...displays.map(d => d.x + d.width)) - minX
  readonly property real totalHeight: Math.max(...displays.map(d => d.y + d.height)) - minY
  readonly property real factor: Math.min((width - Sizes.lg * 2) / totalWidth, (height - Sizes.xxl * 3) / totalHeight)

  Layout.fillWidth: true
  implicitHeight: 180
  clip: true
  radius: Sizes.radiusMd
  color: Theme.colors.surface

  property var landing: null // where the dragged display would go: { x, y, width, height }

  Item {
    id: area
    anchors.centerIn: parent
    width: map.totalWidth * map.factor
    height: map.totalHeight * map.factor

    Rectangle {
      visible: !!map.landing
      x: ((map.landing?.x ?? 0) - map.minX) * map.factor + 2
      y: ((map.landing?.y ?? 0) - map.minY) * map.factor + 2
      width: (map.landing?.width ?? 0) * map.factor - 4
      height: (map.landing?.height ?? 0) * map.factor - 4
      radius: Sizes.radiusSm
      color: Theme.colors.accent
      opacity: 0.4
    }

    Repeater {
      model: map.displays

      Rectangle {
        id: tile
        required property var modelData
        readonly property bool active: modelData.name === map.selected

        // While dragging, and until niri has moved the display
        property real offsetX: 0
        property real offsetY: 0

        x: (modelData.x - map.minX) * map.factor + 2 + offsetX
        y: (modelData.y - map.minY) * map.factor + 2 + offsetY
        z: mouse.dragging ? 1 : 0
        opacity: mouse.dragging ? 0.85 : 1
        width: modelData.width * map.factor - 4
        height: modelData.height * map.factor - 4
        radius: Sizes.radiusSm
        color: mouse.containsMouse ? Theme.colors.surfaceHover : Theme.colors.background
        border.width: active ? 2 : 1
        border.color: active ? Theme.colors.accent : Theme.colors.border

        Text {
          anchors.fill: parent
          anchors.margins: Sizes.xs
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: tile.modelData.title
          wrapMode: Text.Wrap
          elide: Text.ElideRight
          color: Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.small
          font.bold: tile.active
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
          preventStealing: true // or the page would scroll instead

          property bool dragging: false
          property point start

          onPressed: e => {
            start = mapToItem(area, e.x, e.y)
            map.picked(tile.modelData.name)
          }
          onPositionChanged: e => {
            if (!pressed || map.displays.length < 2 || DisplayService.busy) return
            const now = mapToItem(area, e.x, e.y)
            const dx = now.x - start.x
            const dy = now.y - start.y
            if (!dragging && Math.hypot(dx, dy) < 5) return // still a click
            dragging = true
            tile.offsetX = dx
            tile.offsetY = dy
            const d = tile.modelData
            const spot = DisplayService.snap(d, d.x + dx / map.factor, d.y + dy / map.factor)
            map.landing = { x: spot.x, y: spot.y, width: d.width, height: d.height }
          }
          onReleased: finish(map.landing)
          onCanceled: finish(null)

          function finish(spot) {
            if (!dragging) return
            const d = tile.modelData
            const moved = !!spot && !DisplayService.busy && (spot.x !== d.x || spot.y !== d.y)
            dragging = false
            map.landing = null
            tile.offsetX = moved ? (spot.x - d.x) * map.factor : 0
            tile.offsetY = moved ? (spot.y - d.y) * map.factor : 0
            if (moved) DisplayService.moveTo(d, spot.x, spot.y)
          }

          // A preview must not outlive the tile, e.g. when a display is unplugged mid-drag.
          Component.onDestruction: if (dragging) map.landing = null
        }
      }
    }
  }
}
