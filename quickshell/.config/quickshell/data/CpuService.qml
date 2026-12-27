pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../lib"

// CPU usage, sampled from /proc/stat, with a rolling history. No UI in here.
Scope {
  id: cpu

  property int interval: 1000      // ms between samples
  property int historyLength: 10   // number of samples kept

  readonly property var history: samples.values // 0..1, oldest first
  readonly property real usage: samples.latest  // 0..1
  readonly property int percent: Math.round(usage * 100)

  property real lastIdle: -1
  property real lastTotal: -1

  function sample() {
    stat.reload()
    // "cpu  user nice system idle iowait irq softirq steal guest guest_nice"
    const fields = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
    const idle = fields[3] + fields[4] // idle + iowait
    const total = fields.reduce((a, b) => a + b, 0)

    if (lastTotal >= 0 && total > lastTotal)
      samples.push(Math.max(0, Math.min(1, 1 - (idle - lastIdle) / (total - lastTotal))))

    lastIdle = idle
    lastTotal = total
  }

  History {
    id: samples
    length: cpu.historyLength
  }

  FileView {
    id: stat
    path: "/proc/stat"
    blockLoading: true
  }

  Timer {
    interval: cpu.interval
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: cpu.sample()
  }
}
