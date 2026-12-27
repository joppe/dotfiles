import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

RowLayout {
  spacing: Sizes.md
  enabled: Audio.ready

  IconButton {
    icon: Audio.icon
    active: Audio.muted
    onClicked: Audio.toggleMute()
  }

  Slider {
    Layout.fillWidth: true
    value: Audio.volume
    danger: Audio.muted
    onMoved: v => Audio.setVolume(v)
  }

  Text {
    Layout.preferredWidth: 40
    horizontalAlignment: Text.AlignRight
    text: Audio.percent + "%"
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }
}
