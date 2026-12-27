import QtQuick
import "../settings"

// Small vertical bar chart. `values` are 0..1, drawn left (oldest) to right (newest).
// Bars turn `warning` above warnAt and `danger` above dangerAt.
Row {
  id: chart

  property var values: []
  property int barWidth: 4
  property int barHeight: 16
  property real warnAt: 0.7
  property real dangerAt: 0.9
  property color barColor: Theme.colors.accent
  property bool showTrack: true

  spacing: 2

  function colorFor(v) {
    if (v >= dangerAt) return Theme.colors.danger
    if (v >= warnAt) return Theme.colors.warning
    return barColor
  }

  Repeater {
    model: chart.values.length

    Rectangle {
      required property int index
      readonly property real value: Math.max(0, Math.min(1, chart.values[index] ?? 0))

      width: chart.barWidth
      height: chart.barHeight
      radius: 1
      color: chart.showTrack ? Theme.colors.track : "transparent"

      Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.max(1, Math.round(parent.value * parent.height))
        radius: 1
        color: chart.colorFor(parent.value)
      }
    }
  }
}
