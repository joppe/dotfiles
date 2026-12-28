import QtQuick
import "../settings"

// Small vertical bar chart. `values` are 0..1, drawn left to right.
// Optional `previous` values (same order) are shown as a dimmed mark on each bar.
// Bars turn `warning` above warnAt and `danger` above dangerAt.
Row {
  id: chart

  property var values: []
  property var previous: []
  property int barWidth: 4
  property int barHeight: 16
  property real warnAt: 0.7
  property real dangerAt: 0.9
  property color barColor: Theme.colors.accent
  property bool showTrack: true

  spacing: 2

  // Height of a value in pixels; always at least 1 so idle bars stay visible.
  function levelFor(v) {
    return Math.max(1, Math.round(v * barHeight))
  }

  function colorFor(v) {
    if (v >= dangerAt) return Theme.colors.danger
    if (v >= warnAt) return Theme.colors.warning
    return barColor
  }

  Repeater {
    model: chart.values.length

    Rectangle {
      id: bar

      required property int index
      readonly property real value: Math.max(0, Math.min(1, chart.values[index] ?? 0))
      readonly property bool hasPrevious: index < chart.previous.length
      readonly property real previousValue: hasPrevious ? Math.max(0, Math.min(1, chart.previous[index])) : 0

      width: chart.barWidth
      height: chart.barHeight
      radius: 1
      color: chart.showTrack ? Theme.colors.track : "transparent"

      Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: chart.levelFor(parent.value)
        radius: 1
        color: chart.colorFor(parent.value)
      }

      // Previous value, hidden when the level is unchanged. An opaque mix, so it stands out on both the track and the bar.
      Rectangle {
        readonly property color base: chart.colorFor(bar.previousValue)

        visible: bar.hasPrevious && chart.levelFor(bar.previousValue) !== chart.levelFor(bar.value)
        width: parent.width
        height: 2
        y: Math.min(parent.height - height, parent.height - chart.levelFor(bar.previousValue))
        color: Qt.tint(Theme.colors.track, Qt.rgba(base.r, base.g, base.b, 0.5))
      }
    }
  }
}
