import QtQuick
import "../components"
import "../data"

VolumeRow {
  enabled: Microphone.ready
  icon: Microphone.icon
  muted: Microphone.muted
  value: Microphone.volume
  onMoved: v => Microphone.setVolume(v)
  onMuteToggled: Microphone.toggleMute()
}
