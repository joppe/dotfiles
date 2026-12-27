import QtQuick
import QtQuick.Layouts
import "../settings"

// Selectable row: radio indicator + label (+ optional sublabel).
Rectangle {
  id: row

  property string label: ""
  property string sublabel: ""
  property bool selected: false
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: content.implicitHeight + Sizes.sm * 2
  radius: Sizes.radiusMd
  opacity: enabled ? 1 : 0.4
  color: mouse.containsMouse || selected ? Theme.colors.surface : "transparent"
  Behavior on color { ColorAnimation { duration: 150 } }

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

    Rectangle {
      implicitWidth: 16
      implicitHeight: 16
      radius: width / 2
      color: "transparent"
      border.width: 2
      border.color: row.selected ? Theme.colors.accent : Theme.colors.textMuted

      Rectangle {
        anchors.centerIn: parent
        width: 8
        height: 8
        radius: width / 2
        color: Theme.colors.accent
        visible: row.selected
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0

      Text {
        Layout.fillWidth: true
        text: row.label
        elide: Text.ElideRight
        color: row.selected ? Theme.colors.text : Theme.colors.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
        font.bold: row.selected
      }

      Text {
        Layout.fillWidth: true
        visible: row.sublabel !== ""
        text: row.sublabel
        elide: Text.ElideRight
        color: Theme.colors.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.small
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: row.clicked()
  }
}
