import QtQuick
import "../settings"

// On/off switch. Emits toggled(); the owner updates `checked` (one-way binding).
Rectangle {
  id: sw

  property bool checked: false
  signal toggled()

  implicitWidth: 40
  implicitHeight: 22
  radius: height / 2
  opacity: enabled ? 1 : 0.4
  color: checked ? Theme.colors.accent : Theme.colors.track
  border.color: Theme.colors.border
  border.width: 1
  Behavior on color { ColorAnimation { duration: 150 } }

  Rectangle {
    width: sw.height - 6
    height: width
    radius: width / 2
    y: 3
    x: sw.checked ? sw.width - width - 3 : 3
    color: sw.checked ? Theme.colors.accentText : Theme.colors.textMuted
    Behavior on x { NumberAnimation { duration: 120 } }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: sw.toggled()
  }
}
