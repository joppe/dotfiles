import QtQuick
import QtQuick.Layouts
import "../settings"

// Row of mutually exclusive options. model: [{ label, value }], emits selected(value).
Rectangle {
  id: control

  property var model: []
  property var current
  signal selected(var value)

  Layout.fillWidth: true
  implicitHeight: 32
  radius: height / 2
  color: Theme.colors.surface

  RowLayout {
    anchors.fill: parent
    anchors.margins: 3
    spacing: 3

    Repeater {
      model: control.model

      Rectangle {
        required property var modelData
        readonly property bool active: modelData.value === control.current

        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: height / 2
        color: active ? Theme.colors.accent
             : mouse.containsMouse ? Theme.colors.surfaceHover
             : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }

        Text {
          anchors.centerIn: parent
          text: parent.modelData.label
          color: parent.active ? Theme.colors.accentText : Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.small
          font.bold: parent.active
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: control.selected(parent.modelData.value)
        }
      }
    }
  }
}
