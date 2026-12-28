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
