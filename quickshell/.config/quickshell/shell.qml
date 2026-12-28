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
  DisplayConfirmWindow {}
  BatteryWarning {}
  IdleLock {}
  NiriTheme {}

  Component.onCompleted: {
    WallpaperService.restore() // re-apply the saved wallpaper
    DisplayService.start()
  }
}
