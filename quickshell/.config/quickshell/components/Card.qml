import QtQuick
import "../settings"

// Themed rounded container. Usage: Card { ColumnLayout { ... } }
Rectangle {
  id: card

  property real padding: Sizes.md
  default property alias content: contentItem.data

  implicitWidth: contentItem.childrenRect.width + padding * 2
  implicitHeight: contentItem.childrenRect.height + padding * 2

  radius: Sizes.radiusLg
  color: Theme.colors.background
  border.color: Theme.colors.border
  border.width: 1

  Item {
    id: contentItem
    anchors {
      fill: parent
      margins: card.padding
    }
  }
}
