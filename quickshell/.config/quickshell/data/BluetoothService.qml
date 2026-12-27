pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import QtQuick
import "../settings"

// All Bluetooth state and actions. No UI in here.
Scope {
  id: bt

  readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
  readonly property bool available: adapter !== null
  readonly property bool enabled: available && adapter.enabled
  readonly property bool blocked: available && adapter.state === BluetoothAdapterState.Blocked
  readonly property bool busy: available && (adapter.state === BluetoothAdapterState.Enabling
                                          || adapter.state === BluetoothAdapterState.Disabling)
  readonly property bool discovering: enabled && adapter.discovering

  readonly property var devices: available ? adapter.devices.values : []
  readonly property var paired: devices.filter(d => d.paired || d.bonded).sort(byConnectedThenName)
  readonly property var nearby: devices.filter(d => !d.paired && !d.bonded && !!d.deviceName).sort(byName)
  readonly property var connected: paired.filter(d => d.connected)

  readonly property string statusIcon: !enabled ? Icons.bluetoothOff
                                     : connected.length > 0 ? Icons.bluetoothConnected
                                     : Icons.bluetoothOn

  // --- actions ---
  function setEnabled(on) { if (available) adapter.enabled = on }
  function toggleEnabled() { setEnabled(!enabled) }
  function setScanning(on) { if (enabled && adapter.discovering !== on) adapter.discovering = on }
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

  function forget(device) { device.forget() }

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
  function battery(device) {
    return device.batteryAvailable ? Math.round(device.battery * 100) : -1
  }

  function statusText(device) {
    if (device.pairing) return "Pairing…"
    switch (device.state) {
    case BluetoothDeviceState.Connecting: return "Connecting…"
    case BluetoothDeviceState.Disconnecting: return "Disconnecting…"
    case BluetoothDeviceState.Connected: {
      const b = battery(device)
      return b >= 0 ? "Connected · " + b + "%" : "Connected"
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

  function byName(a, b) { return a.name.localeCompare(b.name) }
  function byConnectedThenName(a, b) {
    if (a.connected !== b.connected) return a.connected ? -1 : 1
    return byName(a, b)
  }
}
