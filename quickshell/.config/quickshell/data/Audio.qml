pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import "../settings"

// All audio state and actions. No UI in here.
Scope {
  id: audio

  // Output devices: the same list pulsemixer shows (hardware/virtual sinks, no app streams).
  readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property bool ready: sink !== null && sink.audio !== null

  readonly property real volume: ready ? sink.audio.volume : 0
  readonly property bool muted: ready ? sink.audio.muted : false
  readonly property int percent: Math.round(volume * 100)

  readonly property string icon: {
    if (!ready || muted || volume <= 0) return Icons.volumeOff
    if (volume < 0.34) return Icons.volumeLow
    if (volume < 0.67) return Icons.volumeMedium
    return Icons.volumeHigh
  }

  function setVolume(v) {
    if (!ready) return
    sink.audio.volume = Math.max(0, Math.min(1, v))
  }

  function changeVolume(delta) {
    setVolume(volume + delta)
  }

  function toggleMute() {
    if (!ready) return
    sink.audio.muted = !sink.audio.muted
  }

  function setDefaultSink(node) {
    Pipewire.preferredDefaultAudioSink = node
  }

  function isDefault(node) {
    return node !== null && sink !== null && node.id === sink.id
  }

  // Short name, e.g. "Headphones". Descriptions all start with the sound card's name.
  function displayName(node) {
    if (!node) return ""
    return node.nickname || node.description || node.name
  }

  // Full name, or "" when displayName already shows it.
  function fullName(node) {
    return node && node.description !== displayName(node) ? node.description : ""
  }

  // Binds the nodes so their audio properties are live and writable.
  PwObjectTracker {
    objects: audio.sink ? [audio.sink].concat(audio.sinks) : audio.sinks
  }
}
