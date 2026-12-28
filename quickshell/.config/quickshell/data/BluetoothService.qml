pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import QtQuick
import "../settings"

// All Bluetooth state and actions. No UI in here.
// Works across all adapters (e.g. built-in and a dongle or dock): a device known to several
// of them is shown once. Scanning and pairing use a single adapter.
Scope {
  id: bt

  readonly property var adapters: Bluetooth.adapters.values
  readonly property bool available: adapters.length > 0
  readonly property bool enabled: adapters.some(a => a.enabled)
  readonly property bool blocked: available && adapters.every(a => a.state === BluetoothAdapterState.Blocked)
  readonly property bool busy: adapters.some(a => a.state === BluetoothAdapterState.Enabling
                                               || a.state === BluetoothAdapterState.Disabling)

  // The adapter to scan with.
  readonly property var adapter: Bluetooth.defaultAdapter?.enabled ? Bluetooth.defaultAdapter
                                                                   : adapters.find(a => a.enabled) ?? null
  readonly property bool discovering: adapters.some(a => a.discovering)

  // One entry per physical device: the connected one, else a paired one, else the first.
  readonly property var devices: groups(adapters).map(g => g.find(d => d.connected) ?? g.find(isPaired) ?? g[0])
  readonly property var paired: devices.filter(isPaired).sort(byConnectedThenName)
  readonly property var nearby: devices.filter(d => !isPaired(d) && !!d.deviceName).sort(byName)
  readonly property var connected: paired.filter(d => d.connected)

  function isPaired(d) { return d.paired || d.bonded }

  // Same address, or same name on another adapter: some mice use a new address per pairing.
  function isSame(a, b) {
    return a.adapter !== b.adapter
        && (a.address === b.address || (!!a.deviceName && a.deviceName === b.deviceName))
  }

  function groups(list) {
    const result = []
    for (const a of list) {
      for (const d of a.devices.values) {
        const group = result.find(g => g.every(other => isSame(d, other)))
        if (group) group.push(d)
        else result.push([d])
      }
    }
    return result
  }

  readonly property string statusIcon: !enabled ? Icons.bluetoothOff
                                     : connected.length > 0 ? Icons.bluetoothConnected
                                     : Icons.bluetoothOn

  // --- actions ---
  function setEnabled(on) { for (const a of adapters) a.enabled = on }
  function toggleEnabled() { setEnabled(!enabled) }
  function setScanning(on) {
    if (on) { if (adapter) adapter.discovering = true }
    else for (const a of adapters) if (a.discovering) a.discovering = false
  }
  function toggleScanning() { setScanning(!discovering) }

  function toggleConnection(device) {
    if (device.connected) device.disconnect()
    else device.connect()
  }

  // Pair, then trust and connect once pairing succeeds.
  property BluetoothDevice pendingPair: null
  function pair(device) {
    pendingPair = device
    device.pair()
  }
  function cancelPair(device) {
    device.cancelPair()
    pendingPair = null
  }

  // Forget it on every adapter, or it would show up again right away.
  function forget(device) {
    for (const d of groups(adapters).find(g => g.includes(device)) ?? [device])
      if (isPaired(d)) d.forget()
  }

  Connections {
    target: bt.pendingPair
    function onPairedChanged() {
      const d = bt.pendingPair
      if (d && d.paired) {
        d.trusted = true
        d.connect()
        bt.pendingPair = null
      }
    }
    function onPairingChanged() {
      const d = bt.pendingPair
      if (d && !d.pairing && !d.paired) bt.pendingPair = null // failed or cancelled
    }
  }

  // --- helpers ---
  function batteryText(device) {
    if (!device.batteryAvailable) return ""
    const rough = BatteryService.roughLevels.find(l => l.serial === device.address.toLowerCase())
    return rough ? BatteryService.roughText(rough) : Math.round(device.battery * 100) + "%"
  }

  function statusText(device) {
    if (device.pairing) return "Pairing…"
    switch (device.state) {
    case BluetoothDeviceState.Connecting: return "Connecting…"
    case BluetoothDeviceState.Disconnecting: return "Disconnecting…"
    case BluetoothDeviceState.Connected: {
      const b = batteryText(device)
      return b ? "Connected · " + (b.endsWith("%") ? b : "battery " + b.toLowerCase()) : "Connected"
    }
    default: return device.paired || device.bonded ? "Not connected" : device.address
    }
  }

  function isBusy(device) {
    return device.pairing
        || device.state === BluetoothDeviceState.Connecting
        || device.state === BluetoothDeviceState.Disconnecting
  }

  function deviceIcon(device) {
    const i = device.icon || ""
    if (i.includes("headset")) return Icons.headset
    if (i.includes("headphone")) return Icons.headphones
    if (i.startsWith("audio")) return Icons.speaker
    if (i.includes("mouse")) return Icons.mouse
    if (i.includes("keyboard")) return Icons.keyboard
    if (i.includes("gaming")) return Icons.gamepad
    if (i.includes("phone")) return Icons.phone
    if (i.includes("computer")) return Icons.laptop
    return Icons.bluetoothOn
  }

  function isMouseOrKeyboard(device) {
    return ["input-mouse", "input-keyboard"].includes(device.icon)
  }

  function byName(a, b) { return a.name.localeCompare(b.name) }
  function byConnectedThenName(a, b) {
    if (a.connected !== b.connected) return a.connected ? -1 : 1
    return byName(a, b)
  }
}
