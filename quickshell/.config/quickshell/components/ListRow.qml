import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../settings"

// Generic list row: icon (a glyph, or an `image` source), title, subtitle and trailing actions (default property).
// Set `clickable` to make the whole row emit clicked(); buttons inside stay independent.
Rectangle {
  id: row

  property string icon: ""
  property color iconColor: Theme.colors.textMuted
  property string image: ""
  property string title: ""
  property bool titleBold: false
  property string subtitle: ""
  property color subtitleColor: Theme.colors.textMuted
  property bool highlighted: false
  property bool clickable: false
  signal clicked()

  default property alias actions: actionRow.data

  Layout.fillWidth: true
  implicitHeight: content.implicitHeight + Sizes.sm * 2
  radius: Sizes.radiusMd
  color: mouse.containsMouse || highlighted ? Theme.colors.surface : "transparent"
  Behavior on color { ColorAnimation { duration: 150 } }

  // Behind the content, so action buttons get their own clicks.
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: row.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: if (row.clickable) row.clicked()
  }

  RowLayout {
    id: content
    anchors {
      left: parent.left
      right: parent.right
      verticalCenter: parent.verticalCenter
      leftMargin: Sizes.sm
      rightMargin: Sizes.sm
    }
    spacing: Sizes.sm

    Text {
      visible: row.icon !== ""
      Layout.preferredWidth: 22
      horizontalAlignment: Text.AlignHCenter
      text: row.icon
      color: row.iconColor
      font.family: Fonts.family
      font.pixelSize: Fonts.icon
    }

    IconImage {
      visible: row.image !== ""
      implicitSize: 22
      source: row.image
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0

      Text {
        Layout.fillWidth: true
        text: row.title
        elide: Text.ElideRight
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
        font.bold: row.titleBold
      }

      Text {
        Layout.fillWidth: true
        visible: row.subtitle !== ""
        text: row.subtitle
        elide: Text.ElideRight
        color: row.subtitleColor
        font.family: Fonts.family
        font.pixelSize: Fonts.small
      }
    }

    RowLayout {
      id: actionRow
      spacing: Sizes.xs
    }
  }
}
