import QtQuick
import "../settings"

// Generic 0..1 slider. Emits moved(value) on click, drag and wheel;
// the owner decides what to do with it (keeps `value` a one-way binding).
Item {
  id: slider

  property real value: 0
  property real stepSize: 0.05
  property bool danger: false
  signal moved(real value)

  implicitWidth: 200
  implicitHeight: 20
  opacity: enabled ? 1 : 0.4

  readonly property real clamped: Math.max(0, Math.min(1, value))
  readonly property color fillColor: danger ? Theme.colors.danger : Theme.colors.accent

  function emitAt(x) {
    moved(Math.max(0, Math.min(1, x / width)))
  }

  Rectangle {
    id: track
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width
    height: 6
    radius: height / 2
    color: Theme.colors.track

    Rectangle {
      width: slider.clamped * parent.width
      height: parent.height
      radius: parent.radius
      color: slider.fillColor
      Behavior on color { ColorAnimation { duration: 150 } }
    }
  }

  Rectangle {
    id: handle
    width: 16
    height: 16
    radius: width / 2
    anchors.verticalCenter: parent.verticalCenter
    x: slider.clamped * (slider.width - width)
    color: Theme.colors.text
    border.color: slider.fillColor
    border.width: 2
    scale: mouse.pressed || mouse.containsMouse ? 1.15 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    preventStealing: true
    onPressed: e => slider.emitAt(e.x)
    onPositionChanged: e => { if (pressed) slider.emitAt(e.x) }
    onWheel: e => {
      const steps = e.angleDelta.y / 120
      slider.moved(Math.max(0, Math.min(1, slider.value + steps * slider.stepSize)))
    }
  }
}
