pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Choices made in the UI, persisted to ~/.local/state/quickshell/by-shell/<id>/settings.json.
Scope {
  property alias theme: adapter.theme
  property alias wallpaper: adapter.wallpaper
  property alias wallpaperMode: adapter.wallpaperMode
  property alias doNotDisturb: adapter.doNotDisturb

  FileView {
    path: Quickshell.statePath("settings.json")
    printErrors: false
    blockLoading: true // read before the UI is built, so the saved theme applies from the start
    onAdapterUpdated: writeAdapter()
    onLoadFailed: error => { if (error === FileViewError.FileNotFound) writeAdapter() }

    JsonAdapter {
      id: adapter
      property string theme: "CatppuccinMocha"
      property string wallpaper: ""          // absolute path; "" = leave swaybg alone
      property string wallpaperMode: "fill"  // swaybg -m: fill, fit, center, stretch, tile
      property bool doNotDisturb: false      // no notification popups, except urgent ones
    }
  }
}
