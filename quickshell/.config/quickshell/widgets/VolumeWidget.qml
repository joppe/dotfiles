import QtQuick
import "../components"
import "../data"

VolumeRow {
  enabled: Audio.ready
  icon: Audio.icon
  muted: Audio.muted
  value: Audio.volume
  onMoved: v => Audio.setVolume(v)
  onMuteToggled: Audio.toggleMute()
}
