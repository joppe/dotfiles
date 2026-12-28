import QtQuick
import QtQuick.Layouts
import "../data"
import "../settings"

// The enabled displays as they are arranged, to scale. Click one to select it.
Rectangle {
  id: map

  property string selected: "" // display name
  signal picked(string name)

  readonly property var displays: DisplayService.enabledDisplays
  readonly property real minX: Math.min(...displays.map(d => d.x))
  readonly property real minY: Math.min(...displays.map(d => d.y))
  readonly property real totalWidth: Math.max(...displays.map(d => d.x + d.width)) - minX
  readonly property real totalHeight: Math.max(...displays.map(d => d.y + d.height)) - minY
  readonly property real factor: Math.min((width - Sizes.lg * 2) / totalWidth, (height - Sizes.lg * 2) / totalHeight)

  Layout.fillWidth: true
  implicitHeight: 140
  radius: Sizes.radiusMd
  color: Theme.colors.surface

  Item {
    anchors.centerIn: parent
    width: map.totalWidth * map.factor
    height: map.totalHeight * map.factor

    Repeater {
      model: map.displays

      Rectangle {
        id: tile
        required property var modelData
        readonly property bool active: modelData.name === map.selected

        x: (modelData.x - map.minX) * map.factor + 2
        y: (modelData.y - map.minY) * map.factor + 2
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
          cursorShape: Qt.PointingHandCursor
          onClicked: map.picked(tile.modelData.name)
        }
      }
    }
  }
}
