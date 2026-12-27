pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// Tray icons of running applications (StatusNotifierItem). No UI in here.
// Apps register an item while they run and unregister when they exit,
// so this list only ever holds running apps.
Scope {
  id: tray

  readonly property var items: SystemTray.items.values
  readonly property bool empty: items.length === 0

  // Some apps send "name?path=/dir" instead of a resolvable icon; turn that into a file URL.
  function iconSource(item) {
    const icon = item.icon || ""
    if (icon.includes("?path=")) {
      const [name, path] = icon.split("?path=")
      return "file://" + path + "/" + name.slice(name.lastIndexOf("/") + 1)
    }
    return icon
  }

  function tooltip(item) {
    return item.tooltipTitle || item.title || item.id
  }
}
