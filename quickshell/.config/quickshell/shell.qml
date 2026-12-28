//@ pragma ShellId joppe-shell
// Fixed ID, so saved settings are shared no matter which path the shell is launched from.

import Quickshell
import QtQuick
import "./data"
import "./windows"

Scope {
  Bar {}
  NetworkWindow {}
  AudioWindow {}
  BluetoothWindow {}
  BatteryWindow {}
  SettingsWindow {}
  CalendarWindow {}
  PowerWindow {}
  LauncherWindow {}
  OsdWindow {}
  NotificationWindow {}
  NotificationPopups {}
  PolkitWindow {}
  BatteryWarning {}
  IdleLock {}
  NiriTheme {}

  // Re-apply the saved wallpaper on startup.
  Component.onCompleted: WallpaperService.restore()
}
