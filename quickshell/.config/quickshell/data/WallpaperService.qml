pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel
import "../settings"

// Wallpaper picking via swaybg. No UI in here.
// swaybg runs detached (it survives quitting or reloading the shell). When switching,
// the new swaybg is started before the old one is killed, so there is no black flash.
// The choice is saved in UserSettings and re-applied on startup.
Scope {
  id: wallpaper

  readonly property string directory: Config.wallpaperDir // set in config.json
  readonly property string current: UserSettings.wallpaper
  readonly property string mode: UserSettings.wallpaperMode
  readonly property var modes: ["fill", "fit", "center", "stretch", "tile"]

  // [{ path, name }]
  property var images: []

  function apply(path, newMode) {
    if (!path) return
    restorePending = false
    const m = newMode ?? mode
    UserSettings.wallpaper = path
    UserSettings.wallpaperMode = m
    Quickshell.execDetached(["sh", "-c", `
      old=$(pgrep -x swaybg)
      setsid -f swaybg -i "$1" -m "$2" >/dev/null 2>&1
      sleep 0.5
      [ -n "$old" ] && kill $old
    `, "sh", path, m])
  }

  function setMode(m) {
    if (current) apply(current, m)
    else UserSettings.wallpaperMode = m
  }

  // On startup: re-apply the saved wallpaper unless swaybg already shows it.
  // The settings may still be loading at that point, so wait until there is a path.
  property bool restorePending: false

  function restore() {
    restorePending = true
    tryRestore()
  }

  function tryRestore() {
    if (!restorePending || !current) return
    restorePending = false
    restoreCheck.running = true
  }

  onCurrentChanged: tryRestore()

  Process {
    id: restoreCheck
    command: ["pgrep", "-a", "-x", "swaybg"]
    stdout: StdioCollector {
      onStreamFinished: {
        const showing = text.includes("-i " + wallpaper.current + " ") && text.includes("-m " + wallpaper.mode)
        if (!showing) wallpaper.apply(wallpaper.current)
      }
    }
  }

  // `qs -p <dir> ipc call wallpaper set /path/to/image.jpg` / `... wallpaper mode fit`
  IpcHandler {
    target: "wallpaper"
    function set(path: string): void { wallpaper.apply(path) }
    function mode(m: string): void { wallpaper.setMode(m) }
    function get(): string { return wallpaper.current }
  }

  function rebuild() {
    const list = []
    for (let i = 0; i < folder.count; i++)
      list.push({ path: folder.get(i, "filePath"), name: folder.get(i, "fileBaseName") })
    images = list
  }

  FolderListModel {
    id: folder
    folder: "file://" + wallpaper.directory
    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP"]
    showDirs: false
    sortField: FolderListModel.Name
    onStatusChanged: if (status === FolderListModel.Ready) wallpaper.rebuild()
    onCountChanged: if (status === FolderListModel.Ready) wallpaper.rebuild()
  }
}
