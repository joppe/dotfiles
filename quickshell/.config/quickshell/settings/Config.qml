pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// User-editable configuration: config.json next to shell.qml.
// Edit it by hand; changes apply live when the file is saved.
// Missing keys fall back to the defaults below (and are written back on first run).
// (Choices made in the UI, like the active theme, live in UserSettings instead.)
Scope {
  id: config

  // Folder the wallpaper picker shows images from. "~" is expanded.
  readonly property string wallpaperDir: expandHome(adapter.wallpaperDir)

  function expandHome(path) {
    return path.startsWith("~/") || path === "~" ? Quickshell.env("HOME") + path.slice(1) : path
  }

  FileView {
    path: Quickshell.shellDir + "/config.json"
    blockLoading: true
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoadFailed: error => { if (error === FileViewError.FileNotFound) writeAdapter() }

    JsonAdapter {
      id: adapter
      property string wallpaperDir: "~/stack/images/wallpapers-2"
    }
  }
}
