pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import "../settings"

// Laptop battery, other device batteries and power profiles. No UI in here.
Scope {
  id: battery

  readonly property int lowLevel: 20
  readonly property int criticalLevel: 10

  // --- laptop battery ---
  readonly property UPowerDevice device: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
  readonly property UPowerDevice display: UPower.displayDevice
  readonly property bool available: device !== null && device.isPresent

  readonly property int percent: available ? Math.round(display.percentage * 100) : 0
  readonly property int state: available ? display.state : UPowerDeviceState.Unknown
  readonly property bool onBattery: UPower.onBattery
  readonly property bool charging: state === UPowerDeviceState.Charging
  readonly property bool full: state === UPowerDeviceState.FullyCharged
  readonly property bool low: onBattery && percent <= lowLevel
  readonly property bool critical: onBattery && percent <= criticalLevel

  readonly property real watts: available ? Math.abs(device.changeRate) : 0
  readonly property real energy: available ? device.energy : 0
  readonly property real energyFull: available ? device.energyCapacity : 0
  readonly property real health: available && device.healthSupported ? device.healthPercentage : -1

  readonly property string statusText: {
    if (!available) return "No battery"
    switch (state) {
    case UPowerDeviceState.Charging: return "Charging"
    case UPowerDeviceState.Discharging: return "On battery"
    case UPowerDeviceState.FullyCharged: return "Fully charged"
    case UPowerDeviceState.PendingCharge:
      return hasChargeLimit && percent >= chargeStart ? "Plugged in · held by charge limit" : "Plugged in, not charging"
    case UPowerDeviceState.Empty: return "Empty"
    default: return onBattery ? "On battery" : "Plugged in"
    }
  }

  readonly property string timeText: {
    if (!available) return ""
    if (charging && device.timeToFull > 0) return formatDuration(device.timeToFull) + " until full"
    if (onBattery && device.timeToEmpty > 0) return formatDuration(device.timeToEmpty) + " remaining"
    return ""
  }

  readonly property string icon: iconFor(percent, charging || (!onBattery && !full && state !== UPowerDeviceState.PendingCharge))

  readonly property color color: critical ? Theme.colors.danger
                                : low ? Theme.colors.warning
                                : charging ? Theme.colors.success
                                : Theme.colors.text

  // --- kernel extras not exposed by UPower (sysfs: /sys/class/power_supply/BAT0/...) ---
  readonly property string sysfsDir: available ? "/sys/class/power_supply/" + device.nativePath + "/" : ""
  readonly property int cycles: readInt(cycleFile)
  readonly property int chargeStart: readInt(startFile)
  readonly property int chargeEnd: readInt(endFile)
  readonly property bool hasChargeLimit: chargeEnd > 0 && chargeEnd < 100

  function refreshSysfs() {
    cycleFile.reload()
    startFile.reload()
    endFile.reload()
    levelProc.running = true
  }

  FileView { id: cycleFile; path: battery.sysfsDir ? battery.sysfsDir + "cycle_count" : ""; printErrors: false }
  FileView { id: startFile; path: battery.sysfsDir ? battery.sysfsDir + "charge_control_start_threshold" : ""; printErrors: false }
  FileView { id: endFile; path: battery.sysfsDir ? battery.sysfsDir + "charge_control_end_threshold" : ""; printErrors: false }

  // --- other devices (mouse, keyboard, headphones, ...) ---
  readonly property var otherDevices: UPower.devices.values.filter(d =>
    !d.isLaptopBattery && !d.powerSupply && d.type !== UPowerDeviceType.LinePower && d.isPresent)

  // Some devices only know a rough level; UPower's percentage is made up for those.
  // [{ path, level, serial }], level: Full, High, Normal, Low, Critical or Unknown.
  // The serial is the address for Bluetooth devices.
  property var roughLevels: []

  // Read again whenever a device appears or its charge changes.
  readonly property string deviceStates: otherDevices.map(d => [d.nativePath, d.percentage, d.state].join(" ")).join()
  onDeviceStatesChanged: levelProc.running = true

  function roughLevel(d) { return roughLevels.find(l => l.path === d.nativePath) ?? null }

  function levelText(d) {
    const rough = roughLevel(d)
    return rough ? roughText(rough) : Math.round(d.percentage * 100) + "%"
  }

  // The level in words, else the approximate number the device itself reports over Bluetooth.
  function roughText(rough) {
    if (rough.level !== "Unknown") return rough.level
    const device = BluetoothService.devices.find(b => b.address.toLowerCase() === rough.serial)
    return device?.batteryAvailable ? "~" + Math.round(device.battery * 100) + "%" : "Unknown"
  }

  Process {
    id: levelProc
    command: ["sh", "-c", `
      for d in /sys/class/power_supply/*; do
        [ ! -e "$d/capacity" ] && [ -e "$d/capacity_level" ] || continue
        echo "\${d##*/} $(cat "$d/capacity_level") $(cat "$d/serial_number" 2>/dev/null)"
      done; true`]
    stdout: StdioCollector {
      onStreamFinished: battery.roughLevels = text.trim().split("\n").filter(l => l).map(line => {
        const [path, level, serial] = line.split(" ")
        return { path: path, level: level, serial: (serial ?? "").toLowerCase() }
      })
    }
  }

  function deviceName(d) {
    return d.model || UPowerDeviceType.toString(d.type)
  }

  function deviceIcon(d) {
    switch (d.type) {
    case UPowerDeviceType.Mouse: return Icons.mouse
    case UPowerDeviceType.Keyboard: return Icons.keyboard
    case UPowerDeviceType.Headset: return Icons.headset
    case UPowerDeviceType.Headphones: return Icons.headphones
    case UPowerDeviceType.Speakers: return Icons.speaker
    case UPowerDeviceType.Phone: return Icons.phone
    case UPowerDeviceType.GamingInput: return Icons.gamepad
    default: return iconFor(Math.round(d.percentage * 100), false)
    }
  }

  // --- power profiles (needs power-profiles-daemon) ---
  // PowerProfiles is only touched once the daemon is known to exist, to avoid startup warnings.
  property bool profilesAvailable: false
  readonly property int profile: profilesAvailable ? PowerProfiles.profile : PowerProfile.Balanced
  readonly property bool hasPerformance: profilesAvailable && PowerProfiles.hasPerformanceProfile
  readonly property string degradation: profilesAvailable && PowerProfiles.degradationReason !== PerformanceDegradationReason.None
                                        ? PerformanceDegradationReason.toString(PowerProfiles.degradationReason) : ""

  function setProfile(p) {
    if (profilesAvailable) PowerProfiles.profile = p
  }

  Process {
    command: ["busctl", "--system", "introspect", "org.freedesktop.UPower.PowerProfiles",
              "/org/freedesktop/UPower/PowerProfiles"]
    running: true
    stdout: StdioCollector {}
    onExited: code => battery.profilesAvailable = code === 0
  }

  // --- helpers ---
  function iconFor(pct, isCharging) {
    const i = Math.max(0, Math.min(10, Math.round(pct / 10)))
    return (isCharging ? Icons.batteryChargingLevels : Icons.batteryLevels)[i]
  }

  function readInt(file) {
    const v = parseInt(file.text())
    return isNaN(v) ? -1 : v
  }

  function formatDuration(seconds) {
    const h = Math.floor(seconds / 3600)
    const m = Math.round((seconds % 3600) / 60)
    return h > 0 ? h + "h " + m + "m" : m + "m"
  }
}
