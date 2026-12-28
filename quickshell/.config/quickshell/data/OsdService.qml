pragma Singleton

import Quickshell
import QtQuick

// Decides when the on-screen popup shows, and for what. No UI in here.
// It reacts to the values themselves, so it works for media keys, scrolling and other apps alike.
Scope {
  id: osd

  property int duration: 1500 // ms the popup stays after the last change

  property string kind: "volume" // "volume" or "brightness"
  property bool open: false

  readonly property bool muted: kind === "volume" && Audio.muted
  readonly property string icon: kind === "volume" ? Audio.icon : BrightnessService.icon
  readonly property real value: kind === "volume" ? Audio.volume : BrightnessService.value
  readonly property int percent: kind === "volume" ? Audio.percent : BrightnessService.percent

  function show(what) {
    if (settle.running) return
    if (what === "volume" && Dialogs.active === "audio") return // the slider is already visible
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
    target: BrightnessService
    function onPercentChanged() { osd.show("brightness") }
  }

  Timer {
    id: hide
    interval: osd.duration
    onTriggered: osd.open = false
  }

  // Ignore the first values after startup and after switching output device.
  Timer {
    id: settle
    interval: 1000
    running: true
  }
}
