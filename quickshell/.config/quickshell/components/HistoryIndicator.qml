import QtQuick
import QtQuick.Layouts
import "../settings"

// Icon + bar chart + label, for the bar.
RowLayout {
  id: indicator

  property string icon: ""
  property var values: []
  property string label: ""
  property alias chart: chart

  spacing: Sizes.xs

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
    // Room for two digits, so the bar only shifts at "100%".
    Layout.minimumWidth: 24
    text: indicator.label
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
