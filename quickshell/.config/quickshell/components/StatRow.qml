import QtQuick
import QtQuick.Layouts
import "../settings"

// "Label ........ value" row.
RowLayout {
  property string label: ""
  property string value: ""
  property color valueColor: Theme.colors.text

  Layout.fillWidth: true
  spacing: Sizes.sm

  Text {
    Layout.fillWidth: true
    text: parent.label
    color: Theme.colors.textMuted
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }

  Text {
    text: parent.value
    color: parent.valueColor
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
