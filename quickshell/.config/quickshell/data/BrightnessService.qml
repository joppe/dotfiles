pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// Laptop screen brightness, read from sysfs. No UI in here.
// brightnessctl writes to the watched file, so changes arrive without polling.
Scope {
  id: brightness

  property string device: "" // e.g. "intel_backlight"
  readonly property string directory: "/sys/class/backlight/" + device + "/"
  readonly property bool available: device !== "" && max > 0

  property int raw: 0
  property int max: 0
  readonly property real value: max > 0 ? raw / max : 0 // 0..1
  readonly property int percent: Math.round(value * 100)

  readonly property string icon: value < 0.34 ? Icons.brightnessLow
                               : value < 0.67 ? Icons.brightnessMedium
                               : Icons.brightnessHigh

  // 0..1, but never fully dark. While dragging, only the newest value is sent.
  property int wanted: -1

  function set(v) {
    wanted = Math.max(1, Math.round(v * 100))
    if (!setter.running) send()
  }

  function send() {
    setter.command = ["brightnessctl", "--class=backlight", "set", wanted + "%"]
    wanted = -1
    setter.running = true
  }

  Process {
    id: setter
    onExited: if (brightness.wanted >= 0) Qt.callLater(brightness.send)
  }

  function parse(text) {
    const v = parseInt(text)
    return isNaN(v) ? 0 : v
  }

  Process {
    running: true
    command: ["sh", "-c", "ls /sys/class/backlight | head -n 1"]
    stdout: StdioCollector {
      onStreamFinished: brightness.device = text.trim()
    }
  }

  FileView {
    path: brightness.device ? brightness.directory + "max_brightness" : ""
    printErrors: false
    onLoaded: brightness.max = brightness.parse(text())
  }

  FileView {
    path: brightness.device ? brightness.directory + "brightness" : ""
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: brightness.raw = brightness.parse(text())
  }
}
