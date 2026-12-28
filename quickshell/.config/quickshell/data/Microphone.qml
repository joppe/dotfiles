pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import "../settings"

// Microphone (default audio input) state and actions. No UI in here.
Scope {
  id: microphone

  // Input devices, no app streams.
  readonly property var sources: Pipewire.nodes.values.filter(isDevice)

  readonly property PwNode source: Pipewire.defaultAudioSource
  readonly property bool ready: source !== null && source.audio !== null

  readonly property real volume: ready ? source.audio.volume : 0
  readonly property bool muted: ready ? source.audio.muted : false
  readonly property int percent: Math.round(volume * 100)

  // True while an app is recording from any microphone, not just the default one.
  readonly property var recordings: Pipewire.linkGroups.values.filter(g =>
    isDevice(g.source) && g.target !== null && g.target.isStream)
  readonly property bool inUse: recordings.some(g => g.state === PwLinkState.Active)

  readonly property string icon: !ready || muted || volume <= 0 ? Icons.microphoneOff : Icons.microphone

  function isDevice(node) {
    return node !== null && node.audio !== null && !node.isSink && !node.isStream
  }

  function setVolume(v) {
    if (ready) source.audio.volume = Math.max(0, Math.min(1, v))
  }

  function toggleMute() {
    if (ready) source.audio.muted = !source.audio.muted
  }

  function setDefault(node) {
    Pipewire.preferredDefaultAudioSource = node
  }

  function isDefault(node) {
    return node !== null && source !== null && node.id === source.id
  }

  // Keeps the audio properties and link states live.
  PwObjectTracker {
    objects: microphone.sources.concat(microphone.recordings)
  }
}
