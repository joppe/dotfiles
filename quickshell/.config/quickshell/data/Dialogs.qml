pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Which dialog is open (at most one) and on which screen.
Scope {
  id: dialogs

  property string active: ""
  property var screen: null

  function toggle(name, targetScreen) {
    if (active === name) {
      active = ""
      return
    }
    if (targetScreen) screen = targetScreen
    active = name
  }

  function close() {
    active = ""
  }

  // `qs -p <dir> ipc call dialogs toggle audio` (or bluetooth, launcher, ...), e.g. for keybinds.
  IpcHandler {
    target: "dialogs"
    function toggle(name: string): void { dialogs.toggle(name, null) }
    function close(): void { dialogs.close() }
  }
}
