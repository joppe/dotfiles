import QtQuick
import QtQuick.Layouts
import "../settings"

// Rounded bar segment. Usage: Pill { Text { ... } } or Pill { RowLayout { ... } }
Rectangle {
  id: pill

  property real leftPadding: Sizes.md
  property real rightPadding: Sizes.md
  property real topPadding: Sizes.xs
  property real bottomPadding: Sizes.xs

  implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
  implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
  Layout.preferredWidth: implicitWidth
  Layout.preferredHeight: implicitHeight

  radius: height / 2
  color: Theme.colors.background
  border.color: Theme.colors.border
  border.width: 1

  default property alias content: contentItem.children

  Item {
    id: contentItem
    anchors {
      fill: parent
      leftMargin: pill.leftPadding
      rightMargin: pill.rightPadding
      topMargin: pill.topPadding
      bottomMargin: pill.bottomPadding
    }
    // Size from the children's implicit size (childrenRect can lag behind nested layouts).
    implicitWidth: children.reduce((w, c) => Math.max(w, c.x + c.implicitWidth), 0)
    implicitHeight: children.reduce((h, c) => Math.max(h, c.y + c.implicitHeight), 0)
  }
}
