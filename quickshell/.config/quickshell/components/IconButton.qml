import QtQuick
import "../settings"

// Round icon button. `active` paints it in the danger colour (e.g. muted).
Rectangle {
  id: button

  property string icon: ""
  property bool active: false
  property int iconSize: Math.round(height / 2)
  signal clicked()

  implicitWidth: 36
  implicitHeight: 36
  radius: width / 2
  opacity: enabled ? 1 : 0.4

  color: active ? Theme.colors.danger
       : mouse.containsMouse ? Theme.colors.surfaceHover
       : Theme.colors.surface

  Behavior on color { ColorAnimation { duration: 150 } }

  Text {
    anchors.centerIn: parent
    text: button.icon
    font.family: Fonts.family
    font.pixelSize: button.iconSize
    color: button.active ? Theme.colors.accentText : Theme.colors.text
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
