pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// CPU usage, total and per core, sampled from /proc/stat. No UI in here.
Scope {
  id: cpu

  property int interval: 1000 // ms between samples

  property real usage: 0          // 0..1, all cores together
  property var cores: []          // 0..1 per core, latest sample
  property var previousCores: []  // same, one sample earlier
  readonly property int percent: Math.round(usage * 100)

  property var lastTimes: ({}) // "cpu" / "cpu0" / ... -> { idle, total }

  function sample() {
    stat.reload()
    const times = {}
    const usages = []
    // "cpu  user nice system idle iowait irq softirq steal guest guest_nice" (total),
    // followed by one "cpuN ..." line per core
    for (const line of stat.text().split("\n")) {
      if (!line.startsWith("cpu")) break
      const parts = line.trim().split(/\s+/)
      const name = parts[0]
      const fields = parts.slice(1, 9).map(Number)
      times[name] = {
        idle: fields[3] + fields[4], // idle + iowait
        total: fields.reduce((a, b) => a + b, 0)
      }

      const value = usageSince(lastTimes[name], times[name])
      if (name === "cpu") usage = value
      else usages.push(value)
    }

    lastTimes = times
    previousCores = cores
    cores = usages
  }

  function usageSince(last, now) {
    if (!last || now.total <= last.total) return 0
    return Math.max(0, Math.min(1, 1 - (now.idle - last.idle) / (now.total - last.total)))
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
