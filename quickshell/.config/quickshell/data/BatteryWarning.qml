import Quickshell
import QtQuick

// Sends one notification when the battery gets low and an urgent one when it is critical.
// Starts over after plugging in. Levels are set in BatteryService. No UI in here.
Scope {
  id: warning

  property bool available: BatteryService.available
  property bool onBattery: BatteryService.onBattery
  property int percent: BatteryService.percent

  readonly property int level: !available || !onBattery ? 0
                             : percent <= BatteryService.criticalLevel ? 2
                             : percent <= BatteryService.lowLevel ? 1
                             : 0

  onLevelChanged: settle.restart()
  onOnBatteryChanged: settle.restart()

  function check() {
    if (!onBattery) state.warned = 0
    if (level <= state.warned) return
    state.warned = level
    notify(level === 2)
  }

  function notify(critical) {
    // mako/config has a longer timeout for the app name "Battery".
    Quickshell.execDetached(["notify-send", "-a", "Battery",
      "-u", critical ? "critical" : "normal",
      critical ? "Battery critical: " + percent + "%" : "Battery low: " + percent + "%",
      critical ? "Plug in now." : (BatteryService.timeText || "Plug in soon.")])
  }

  // Kept across shell reloads, so editing the config doesn't repeat a warning.
  PersistentProperties {
    id: state
    reloadableId: "batteryWarning"
    property int warned: 0 // highest level already notified
  }

  // Wait for UPower's values to settle (startup, plugging in or out).
  Timer {
    id: settle
    interval: 2000
    running: true
    onTriggered: warning.check()
  }
}
