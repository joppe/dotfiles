import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon: click opens the audio dialog, wheel = volume, middle click = mute.
BarButton {
  property var targetScreen: null

  icon: Audio.icon
  label: Audio.ready ? Audio.percent + "%" : ""
  iconColor: Audio.muted ? Theme.colors.danger : Theme.colors.text

  onClicked: Dialogs.toggle("audio", targetScreen)
  onMiddleClicked: Audio.toggleMute()
  onWheeled: steps => Audio.changeVolume(steps * 0.05)
}
