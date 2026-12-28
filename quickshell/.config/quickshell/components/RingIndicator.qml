import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../settings"

// Icon inside a circular gauge + label, for the bar. `value` is 0..1, clockwise from the top.
// The ring turns `warning` above warnAt and `danger` above dangerAt.
RowLayout {
  id: indicator

  property string icon: ""
  property real value: 0
  property string label: ""
  property int size: 22 // fits the bar height inside a Pill
  property real thickness: 2.5
  property real warnAt: 0.7
  property real dangerAt: 0.9

  readonly property real clamped: Math.max(0, Math.min(1, value))
  readonly property color ringColor: clamped >= dangerAt ? Theme.colors.danger
    : clamped >= warnAt ? Theme.colors.warning
    : Theme.colors.accent

  spacing: Sizes.xs

  Item {
    Layout.preferredWidth: indicator.size
    Layout.preferredHeight: indicator.size
    Layout.alignment: Qt.AlignVCenter

    Shape {
      id: ring

      readonly property real arcRadius: (indicator.size - indicator.thickness) / 2
      property real sweep: indicator.clamped * 360
      property color strokeColor: indicator.ringColor

      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      Behavior on sweep { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
      Behavior on strokeColor { ColorAnimation { duration: 300 } }

      ShapePath {
        strokeColor: Theme.colors.track
        strokeWidth: indicator.thickness
        fillColor: "transparent"
        PathAngleArc {
          centerX: indicator.size / 2
          centerY: indicator.size / 2
          radiusX: ring.arcRadius
          radiusY: ring.arcRadius
          startAngle: 0
          sweepAngle: 360
        }
      }

      ShapePath {
        strokeColor: ring.strokeColor
        strokeWidth: indicator.thickness
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
          centerX: indicator.size / 2
          centerY: indicator.size / 2
          radiusX: ring.arcRadius
          radiusY: ring.arcRadius
          startAngle: -90
          sweepAngle: ring.sweep
        }
      }
    }

    Text {
      anchors.centerIn: parent
      text: indicator.icon
      color: Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.small
    }
  }

  Text {
    text: indicator.label
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
