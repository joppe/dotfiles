import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon, only shown while the microphone is muted or in use.
// Click opens the audio dialog, middle click = mute.
BarButton {
  property var targetScreen: null

  visible: Microphone.ready && (Microphone.muted || Microphone.inUse)
  icon: Microphone.icon
  iconColor: Microphone.muted ? Theme.colors.danger : Theme.colors.accent

  onClicked: Dialogs.toggle("audio", targetScreen)
  onMiddleClicked: Microphone.toggleMute()
}
