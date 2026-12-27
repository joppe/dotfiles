import QtQuick
import "../settings"

// Small pill button with a text label. `primary` = accent, `danger` = danger colour.
Rectangle {
  id: button

  property string text: ""
  property bool primary: false
  property bool danger: false
  signal clicked()

  readonly property bool filled: primary || danger

  implicitWidth: label.implicitWidth + Sizes.md * 2
  implicitHeight: 26
  radius: height / 2
  opacity: !enabled ? 0.4 : (filled && mouse.containsMouse ? 0.85 : 1)
  color: danger ? Theme.colors.danger
       : primary ? Theme.colors.accent
       : mouse.containsMouse ? Theme.colors.surfaceHover
       : Theme.colors.surface
  Behavior on color { ColorAnimation { duration: 150 } }

  Text {
    id: label
    anchors.centerIn: parent
    text: button.text
    color: button.filled ? Theme.colors.accentText : Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.small
    font.bold: true
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
