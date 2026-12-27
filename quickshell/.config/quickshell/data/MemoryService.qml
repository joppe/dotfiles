pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../lib"

// RAM usage, sampled from /proc/meminfo, with a rolling history. No UI in here.
// "Used" = MemTotal - MemAvailable (like `free` and htop), so cache doesn't count as used.
Scope {
  id: memory

  property int interval: 1000
  property int historyLength: 10

  readonly property var history: samples.values // 0..1, oldest first
  readonly property real usage: samples.latest  // 0..1
  readonly property int percent: Math.round(usage * 100)

  property real totalKb: 0
  property real usedKb: 0
  readonly property string usedText: formatGb(usedKb) + " / " + formatGb(totalKb) + " GB"

  function sample() {
    meminfo.reload()
    const values = {}
    for (const line of meminfo.text().split("\n")) {
      const m = line.match(/^(\w+):\s+(\d+)/)
      if (m) values[m[1]] = Number(m[2])
    }
    if (!values.MemTotal) return

    totalKb = values.MemTotal
    usedKb = values.MemTotal - (values.MemAvailable ?? values.MemFree)
    samples.push(Math.max(0, Math.min(1, usedKb / totalKb)))
  }

  function formatGb(kb) {
    return (kb / 1024 / 1024).toFixed(1)
  }

  History {
    id: samples
    length: memory.historyLength
  }

  FileView {
    id: meminfo
    path: "/proc/meminfo"
    blockLoading: true
  }

  Timer {
    interval: memory.interval
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: memory.sample()
  }
}
