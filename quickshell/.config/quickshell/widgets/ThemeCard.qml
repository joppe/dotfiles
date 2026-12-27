import QtQuick
import QtQuick.Layouts
import "../settings"

// Preview of one theme, drawn in that theme's own colours. Click to apply.
Rectangle {
  id: card

  required property var modelData // { id, name, colors }
  readonly property var c: modelData.colors
  readonly property bool selected: modelData.id === Theme.current

  Layout.fillWidth: true
  implicitHeight: content.implicitHeight + Sizes.md * 2
  radius: Sizes.radiusMd
  color: c.background
  border.width: selected ? 2 : 1
  border.color: selected ? Theme.colors.accent : mouse.containsMouse ? Theme.colors.textMuted : Theme.colors.border

  RowLayout {
    id: content
    anchors {
      left: parent.left
      right: parent.right
      verticalCenter: parent.verticalCenter
      margins: Sizes.md
    }
    spacing: Sizes.md

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      Text {
        Layout.fillWidth: true
        text: card.modelData.name
        elide: Text.ElideRight
        color: card.c.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
        font.bold: true
      }

      Text {
        text: card.selected ? "Active" : card.modelData.id + ".qml"
        color: card.selected ? card.c.accent : card.c.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.small
      }
    }

    Row {
      spacing: 4

      Repeater {
        model: [card.c.surface, card.c.accent, card.c.success, card.c.warning, card.c.danger, card.c.text]

        Rectangle {
          required property color modelData
          width: 14
          height: 14
          radius: 7
          color: modelData
          border.width: 1
          border.color: card.c.border
        }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Theme.select(card.modelData.id)
  }
}
