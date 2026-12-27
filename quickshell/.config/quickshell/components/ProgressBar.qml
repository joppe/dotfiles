import QtQuick
import "../settings"

// Read-only 0..1 bar.
Rectangle {
  id: bar

  property real value: 0
  property color fillColor: Theme.colors.accent

  implicitWidth: 200
  implicitHeight: 8
  radius: height / 2
  color: Theme.colors.track

  Rectangle {
    width: Math.max(0, Math.min(1, bar.value)) * parent.width
    height: parent.height
    radius: parent.radius
    color: bar.fillColor
    Behavior on width { NumberAnimation { duration: 200 } }
    Behavior on color { ColorAnimation { duration: 150 } }
  }
}
