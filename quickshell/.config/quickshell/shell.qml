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
  PowerWindow {}

  // Re-apply the saved wallpaper on startup.
  Component.onCompleted: WallpaperService.restore()
}
