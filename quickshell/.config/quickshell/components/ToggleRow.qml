import QtQuick
import QtQuick.Layouts
import "../settings"

// "Icon  Label ........ [switch]" row.
RowLayout {
  id: row

  property string icon: ""
  property string label: ""
  property bool checked: false
  signal toggled()

  Layout.fillWidth: true
  spacing: Sizes.sm

  Text {
    visible: row.icon !== ""
    Layout.preferredWidth: 22
    Layout.leftMargin: Sizes.sm
    horizontalAlignment: Text.AlignHCenter
    text: row.icon
    color: row.checked ? Theme.colors.accent : Theme.colors.textMuted
    font.family: Fonts.family
    font.pixelSize: Fonts.icon
  }

  Text {
    Layout.fillWidth: true
    text: row.label
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }

  Switch {
    Layout.rightMargin: Sizes.sm
    checked: row.checked
    onToggled: row.toggled()
  }
}
