pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick
import "../settings"

// Network status and actions via NetworkManager. No UI in here.
Scope {
  id: net

  readonly property bool available: Networking.backend !== NetworkBackendType.None
  readonly property var devices: Networking.devices.values

  readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null

  readonly property bool wifiEnabled: Networking.wifiEnabled
  readonly property bool wifiBlocked: !Networking.wifiHardwareEnabled
  readonly property var wifiNetwork: wifiDevice ? wifiDevice.networks.values.find(n => n.connected) ?? null : null
  readonly property real signal: wifiNetwork ? wifiNetwork.signalStrength : 0 // 0..1

  readonly property bool wired: wiredDevice !== null
  readonly property bool connected: wired || wifiNetwork !== null
  readonly property bool connecting: devices.some(d => d.state === ConnectionState.Connecting)
  readonly property bool portal: connected && Networking.connectivity === NetworkConnectivity.Portal
  readonly property bool limited: connected
                                  && (Networking.connectivity === NetworkConnectivity.Portal
                                   || Networking.connectivity === NetworkConnectivity.Limited
                                   || Networking.connectivity === NetworkConnectivity.None)

  readonly property string name: wired ? "Ethernet" : wifiNetwork ? wifiNetwork.name : ""
  readonly property string interfaceName: wired ? wiredDevice.name : wifiNetwork ? wifiDevice.name : ""

  readonly property string connectivityText: {
    if (!connected) return "Not connected"
    switch (Networking.connectivity) {
    case NetworkConnectivity.Full: return "Connected"
    case NetworkConnectivity.Portal: return "Sign-in required"
    case NetworkConnectivity.Limited: return "Limited connectivity"
    case NetworkConnectivity.None: return "No internet"
    default: return "Connected"
    }
  }

  // Visible Wi-Fi networks except the connected one: saved first, then by signal.
  readonly property var networks: wifiDevice
    ? wifiDevice.networks.values
        .filter(n => n.name && !n.connected)
        .sort((a, b) => (a.known !== b.known) ? (a.known ? -1 : 1) : b.signalStrength - a.signalStrength)
    : []

  readonly property string icon: {
    if (wired) return limited ? Icons.wifiAlert : Icons.ethernet
    if (wifiNetwork) return limited ? Icons.wifiAlert : signalIcon(signal)
    if (wifiDevice && !wifiEnabled) return Icons.wifiOff
    if (connecting) return Icons.wifiLevels[0]
    return Icons.disconnected
  }

  readonly property color color: !connected ? Theme.colors.textMuted
                               : limited ? Theme.colors.warning
                               : Theme.colors.text

  // --- actions ---
  function setWifiEnabled(on) { Networking.wifiEnabled = on }
  function toggleWifi() { setWifiEnabled(!wifiEnabled) }

  // Live scanning while the dialog is open.
  function setScanning(on) { if (wifiDevice) wifiDevice.scannerEnabled = on }

  function connect(network, password) {
    if (password) network.connectWithPsk(password)
    else network.connect()
  }

  function disconnect() {
    if (wifiNetwork) wifiNetwork.disconnect()
    else if (wiredDevice) wiredDevice.disconnect()
  }

  function forget(network) { network.forget() }

  // Airplane mode = Wi-Fi and Bluetooth both off.
  readonly property bool airplaneMode: !wifiEnabled && !BluetoothService.enabled
  function setAirplaneMode(on) {
    setWifiEnabled(!on)
    BluetoothService.setEnabled(!on)
  }

  function openEditor() { Quickshell.execDetached(["nm-connection-editor"]) }
  function openPortal() { Quickshell.execDetached(["xdg-open", "http://neverssl.com"]) }

  // --- IP address (not exposed by Quickshell; read from nmcli) ---
  property string ipAddress: ""
  function refreshIp() {
    if (!interfaceName) { ipAddress = ""; return }
    ipProc.command = ["nmcli", "-g", "IP4.ADDRESS", "device", "show", interfaceName]
    ipProc.running = true
  }
  onInterfaceNameChanged: refreshIp()
  onConnectedChanged: refreshIp()

  Process {
    id: ipProc
    stdout: StdioCollector {
      onStreamFinished: net.ipAddress = text.split("\n")[0].split(" | ")[0].replace(/\/\d+$/, "").trim()
    }
  }

  // --- helpers ---
  function signalIcon(strength) {
    return Icons.wifiLevels[Math.max(1, Math.ceil(strength * 4))]
  }

  function isSecured(network) {
    return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe
  }

  function isEnterprise(network) {
    return [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192,
            WifiSecurityType.DynamicWep, WifiSecurityType.Leap].includes(network.security)
  }

  // Needs a password typed in before connecting.
  function needsPassword(network) {
    return !network.known && isSecured(network) && !isEnterprise(network)
  }

  function statusText(network) {
    if (network.stateChanging || network.state === ConnectionState.Connecting) return "Connecting…"
    if (network.state === ConnectionState.Disconnecting) return "Disconnecting…"
    if (network.known) return "Saved"
    if (isEnterprise(network)) return "Enterprise · use Advanced settings"
    return isSecured(network) ? "Secured" : "Open"
  }

  function failText(reason) {
    switch (reason) {
    case ConnectionFailReason.NoSecrets: return "Wrong or missing password"
    case ConnectionFailReason.WifiAuthTimeout: return "Authentication timed out"
    case ConnectionFailReason.WifiNetworkLost: return "Network out of range"
    case ConnectionFailReason.WifiClientDisconnected: return "Disconnected"
    case ConnectionFailReason.WifiClientFailed: return "Could not connect"
    default: return "Connection failed"
    }
  }
}
