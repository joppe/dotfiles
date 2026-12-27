import QtQuick
import QtQuick.Layouts
import "../settings"

// Icon + history bar chart + label, for the bar.
RowLayout {
  id: indicator

  property string icon: ""
  property var values: []
  property string label: ""
  property alias chart: chart

  spacing: Sizes.sm

  Text {
    text: indicator.icon
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.barIcon
  }

  BarChart {
    id: chart
    Layout.alignment: Qt.AlignVCenter
    values: indicator.values
    barHeight: 16
  }

  Text {
    Layout.preferredWidth: 34
    horizontalAlignment: Text.AlignRight
    text: indicator.label
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
