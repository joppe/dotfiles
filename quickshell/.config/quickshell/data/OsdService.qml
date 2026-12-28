pragma Singleton

import Quickshell
import QtQuick

// Decides when the on-screen popup shows, and for what. No UI in here.
// It reacts to the values themselves, so it works for media keys, scrolling and other apps alike.
Scope {
  id: osd

  property int duration: 1500 // ms the popup stays after the last change

  property string kind: "volume" // a key of `sources`
  property bool open: false

  readonly property var sources: ({
    volume: Audio,
    microphone: Microphone,
    brightness: BrightnessService
  })
  readonly property var source: sources[kind]
  readonly property bool muted: source.muted ?? false
  readonly property string icon: source.icon
  readonly property real value: source.volume ?? source.value
  readonly property int percent: source.percent

  function show(what) {
    if (settle.running) return
    if (what !== "brightness" && Dialogs.active === "audio") return // the sliders are already visible
    if (what === "brightness" && Dialogs.active === "settings") return
    kind = what
    open = true
    hide.restart()
  }

  Connections {
    target: Audio
    function onPercentChanged() { osd.show("volume") }
    function onMutedChanged() { osd.show("volume") }
    // Another output device has its own volume; that is not a volume change.
    function onSinkChanged() { settle.restart() }
  }

  Connections {
    target: Microphone
    function onPercentChanged() { osd.show("microphone") }
    function onMutedChanged() { osd.show("microphone") }
    function onSourceChanged() { settle.restart() }
  }

  Connections {
    target: BrightnessService
    function onPercentChanged() { osd.show("brightness") }
  }

  Timer {
    id: hide
    interval: osd.duration
    onTriggered: osd.open = false
  }

  // Ignore the first values after startup and after switching audio device.
  Timer {
    id: settle
    interval: 1000
    running: true
  }
}
