import QtQuick
import QtQuick.Layouts
import "../settings"

// Mute button + volume slider + percentage.
RowLayout {
  id: row

  property string icon: ""
  property bool muted: false
  property real value: 0 // 0..1
  signal moved(real value)
  signal muteToggled()

  spacing: Sizes.md

  IconButton {
    icon: row.icon
    active: row.muted
    onClicked: row.muteToggled()
  }

  Slider {
    Layout.fillWidth: true
    value: row.value
    danger: row.muted
    onMoved: v => row.moved(v)
  }

  Text {
    Layout.preferredWidth: 40
    horizontalAlignment: Text.AlignRight
    text: Math.round(row.value * 100) + "%"
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
