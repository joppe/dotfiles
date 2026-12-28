import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// Locks and turns off the screens when idle, and locks before suspend (also on lid close).
// Runs swayidle; times are set in config.json. Apps can hold off the idle timers, e.g. for video.
Scope {
  id: idle

  property real lockMinutes: Config.lockAfterMinutes // 0 = never
  property real screenOffMinutes: Config.screenOffAfterMinutes // 0 = never
  property string lockCommand: "pgrep -x swaylock >/dev/null || swaylock -f"
  property string screenOffCommand: "niri msg action power-off-monitors" // any input turns them on

  function timeout(minutes, command) {
    return minutes > 0 ? ["timeout", Math.max(1, Math.round(minutes * 60)).toString(), command] : []
  }

  Process {
    id: swayidle

    // -w: wait until the screen is locked before letting the laptop suspend
    command: ["swayidle", "-w"]
      .concat(idle.timeout(idle.lockMinutes, idle.lockCommand))
      .concat(idle.timeout(idle.screenOffMinutes, idle.screenOffCommand))
      .concat(["before-sleep", idle.lockCommand, "lock", idle.lockCommand])

    // Start again with the new times. Also runs once at startup, when the config is first read.
    onCommandChanged: {
      running = false
      restart.restart()
    }
    onExited: restart.restart()
  }

  Timer {
    id: restart
    interval: 500
    running: true
    onTriggered: swayidle.running = true
  }
}
