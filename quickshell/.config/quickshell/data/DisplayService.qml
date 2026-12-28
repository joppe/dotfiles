pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Attached displays and their settings, via niri. No UI in here.
// Changes are first applied temporarily (`niri msg output`). Risky ones are undone unless keep()
// is called in time. Kept settings go to a small file that niri/config.kdl includes.
Scope {
  id: service

  // [{ name, id, title, internal, enabled, mode, modes, customMode, scale, x, y, width, height }]
  // Modes are { width, height, rate, key }; x, y, width and height are in logical pixels.
  property var displays: []
  readonly property var enabledDisplays: displays.filter(d => d.enabled)

  property bool busy: false
  property string error: ""

  // Waiting for keep() or revert()
  readonly property int confirmSeconds: 15
  property int secondsLeft: 0
  readonly property bool confirming: secondsLeft > 0

  property var snapshot: null  // { displays, userOff } to go back to
  property var known: ({})     // id → last settings while enabled
  property var userOff: ({})   // id → true if turned off here (and not e.g. by closing the lid)

  // Called once from shell.qml, so that it also guards against having no display at all.
  function start() {
    const off = {}
    for (const id in adapter.displays)
      if (adapter.displays[id].off) off[id] = true
    userOff = off
    writeNiriConfig()
    refresh()
  }

  function refresh() {
    if (busy) recheck.restart()
    else run([], () => {})
  }

  function setScale(display, scale) {
    change([command(display, "scale", scale)])
  }

  function setMode(display, mode) {
    change([command(display, "mode", mode.key)])
  }

  function setEnabled(display, on) {
    if (busy || (!on && enabledDisplays.length < 2)) return
    const before = userOff
    userOff = Object.assign({}, userOff, { [display.id]: !on })
    change([command(display, on ? "on" : "off")], before)
  }

  // Puts a display "left", "right", "above" or "below" another one.
  function place(display, side, other) {
    if (busy) return
    const moved = enabledDisplays.map(d => Object.assign({}, d))
    const d = moved.find(m => m.name === display.name)
    d.x = side === "left" ? other.x - d.width : side === "right" ? other.x + other.width : other.x
    d.y = side === "above" ? other.y - d.height : side === "below" ? other.y + other.height : other.y
    // Keep the top left corner of the whole arrangement at 0,0.
    const left = Math.min(...moved.map(m => m.x))
    const top = Math.min(...moved.map(m => m.y))
    run(moved.map(m => command(m, "position", "set", "--", m.x - left, m.y - top)), ok => {
      if (ok && !snapshot) save()
    })
  }

  // The side of `other` that a display is on, "" if they overlap.
  function sideOf(display, other) {
    return display.x >= other.x + other.width ? "right"
         : display.x + display.width <= other.x ? "left"
         : display.y >= other.y + other.height ? "below"
         : display.y + display.height <= other.y ? "above" : ""
  }

  function keep() {
    if (busy || !confirming) return
    secondsLeft = 0
    snapshot = null
    save()
  }

  function revert() {
    if (busy || !snapshot) return
    secondsLeft = 0
    const old = snapshot
    snapshot = null
    userOff = old.userOff
    const present = old.displays.filter(o => displays.some(d => d.name === o.name))
    const on = present.filter(d => d.enabled)
    run([
      ...on.map(d => command(d, "on")),
      ...on.filter(d => !d.customMode).map(d => command(d, "mode", d.mode.key)),
      ...on.map(d => command(d, "scale", d.scale)),
      ...on.map(d => command(d, "position", "set", "--", d.x, d.y)),
      ...present.filter(d => !d.enabled).map(d => command(d, "off"))
    ], () => {})
  }

  function command(display, ...args) {
    return ["niri", "msg", "output", display.name, ...args].join(" ")
  }

  // Applies a risky change, closes the gaps it leaves, and starts the countdown.
  function change(commands, oldUserOff) {
    if (busy) return
    const before = displays
    if (!snapshot) snapshot = { displays: displays, userOff: oldUserOff ?? userOff }
    secondsLeft = 0
    run(commands, ok => {
      if (!ok) {
        revert()
        error = "niri did not accept that setting."
        return
      }
      run(rearrange(before), () => secondsLeft = confirmSeconds)
    })
  }

  // Commands that keep displays next to each other after one was resized or turned on.
  function rearrange(before) {
    const now = enabledDisplays.map(d => Object.assign({}, d))
    const old = name => before.find(d => d.name === name && d.enabled)
    for (const d of now) {
      const o = old(d.name)
      if (o) { d.x = o.x; d.y = o.y }
    }
    for (const d of now) {
      const o = old(d.name)
      if (o) {
        for (const other of now) {
          const otherOld = old(other.name)
          if (!otherOld || other === d) continue
          if (otherOld.x >= o.x + o.width) other.x += d.width - o.width
          if (otherOld.y >= o.y + o.height) other.y += d.height - o.height
        }
      } else if (now.length > 1 && !now.some(other => other !== d && touches(d, other))) {
        const others = now.filter(other => other !== d)
        d.x = Math.max(...others.map(other => other.x + other.width))
        d.y = others[0].y
      }
    }
    return now.filter(d => displays.some(l => l.name === d.name && (l.x !== d.x || l.y !== d.y)))
              .map(d => command(d, "position", "set", "--", d.x, d.y))
  }

  // Side by side, without overlapping.
  function touches(a, b) {
    const overlapX = Math.min(a.x + a.width, b.x + b.width) - Math.max(a.x, b.x)
    const overlapY = Math.min(a.y + a.height, b.y + b.height) - Math.max(a.y, b.y)
    return (overlapX === 0 && overlapY > 0) || (overlapY === 0 && overlapX > 0)
  }

  // Runs the commands, reads the displays again, then calls done(ok).
  property var done: null

  function run(commands, callback) {
    busy = true
    error = ""
    done = callback
    const apply = commands.length ? `{ ${commands.join(" && ")}; } >/dev/null 2>&1; s=$?; sleep 0.3; echo $s` : "echo 0"
    process.command = ["sh", "-c", apply + "; niri msg --json outputs"]
    process.running = true
  }

  Process {
    id: process
    stdout: StdioCollector {
      onStreamFinished: {
        const split = text.indexOf("\n")
        try {
          service.read(JSON.parse(text.slice(split + 1)))
        } catch (e) {
          console.warn("DisplayService: cannot read displays from niri:", e)
        }
        finish.ok = text.slice(0, split) === "0"
        finish.start()
      }
    }
  }

  // Lets the process end first, so the callback can start it again.
  Timer {
    id: finish
    property bool ok: false
    interval: 50
    onTriggered: {
      if (process.running) { restart(); return }
      const callback = service.done
      service.busy = false
      callback(ok)
      service.ensureVisible()
    }
  }

  function read(outputs) {
    const list = Object.values(outputs)
    // The name niri knows a monitor by, whichever port it is plugged into.
    const describe = o => [o.make, o.model, o.serial ?? "Unknown"].join(" ")
    displays = list.map(o => {
      const id = list.filter(other => describe(other) === describe(o)).length > 1 ? o.name : describe(o)
      const internal = /^(eDP|LVDS|DSI)/.test(o.name)
      const modes = o.modes.map(m => ({
        width: m.width, height: m.height, rate: m.refresh_rate,
        key: `${m.width}x${m.height}@${(m.refresh_rate / 1000).toFixed(3)}`
      }))
      return {
        name: o.name, id: id, internal: internal,
        title: internal ? "Laptop screen" : o.model || o.name,
        enabled: !!o.logical,
        mode: modes[o.current_mode] ?? null,
        customMode: o.is_custom_mode,
        modes: modes.filter((m, i) => modes.findIndex(n => n.key === m.key) === i),
        scale: o.logical?.scale ?? 1,
        x: o.logical?.x ?? 0, y: o.logical?.y ?? 0,
        width: o.logical?.width ?? 0, height: o.logical?.height ?? 0
      }
    }).sort((a, b) => b.internal - a.internal || a.name.localeCompare(b.name))

    const seen = Object.assign({}, known)
    for (const d of enabledDisplays)
      seen[d.id] = { mode: d.customMode ? "" : d.mode?.key ?? "", scale: d.scale, x: d.x, y: d.y }
    known = seen
  }

  // Never leave the user without a picture, e.g. after unplugging the only display that was on.
  function ensureVisible() {
    if (busy || displays.length === 0 || enabledDisplays.length > 0) return
    if (displays.some(d => userOff[d.id])) run([command(displays.find(d => userOff[d.id]), "on")], () => {})
  }

  Connections {
    target: Quickshell
    function onScreensChanged() { recheck.restart() }
  }

  Timer {
    id: recheck
    interval: 500
    onTriggered: service.refresh()
  }

  Timer {
    interval: 1000
    repeat: true
    running: service.confirming && !service.busy
    onTriggered: {
      if (service.secondsLeft === 1) service.revert()
      else service.secondsLeft--
    }
  }

  // Remembers the current settings. Displays that are not attached keep theirs.
  function save() {
    const saved = Object.assign({}, adapter.displays)
    for (const d of displays) {
      const settings = known[d.id] ?? saved[d.id]
      if (settings) saved[d.id] = Object.assign({}, settings, { off: !d.enabled && !!userOff[d.id] })
    }
    adapter.displays = saved
    writeNiriConfig()
  }

  function writeNiriConfig() {
    const quote = s => '"' + s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"'
    const blocks = Object.entries(adapter.displays).map(([id, d]) => [
      `output ${quote(id)} {`,
      ...(d.off ? ["    off"] : []),
      ...(d.mode ? [`    mode ${quote(d.mode)}`] : []),
      `    scale ${d.scale}`,
      `    position x=${d.x} y=${d.y}`,
      "}\n"
    ].join("\n"))
    const content = ["// Written by quickshell (data/DisplayService.qml), do not edit.\n", ...blocks].join("\n")
    if (niriFile.text() !== content) niriFile.setText(content)
  }

  FileView {
    id: niriFile
    path: Quickshell.env("HOME") + "/.local/state/quickshell/niri-displays.kdl"
    blockLoading: true
    printErrors: false // missing on first run
  }

  FileView {
    path: Quickshell.statePath("displays.json")
    blockLoading: true
    printErrors: false
    onAdapterUpdated: writeAdapter()

    JsonAdapter {
      id: adapter
      property var displays: ({}) // id → { mode, scale, x, y, off }
    }
  }
}
