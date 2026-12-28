import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// Gives niri's focus ring the accent colour of the active theme.
// Writes a small file that niri/config.kdl includes; niri reloads it by itself.
Scope {
  id: niri

  readonly property string content: `// Written by quickshell (data/NiriTheme.qml), do not edit.
layout {
    focus-ring {
        active-color "${Theme.colors.accent}"
    }
}
`

  function write() {
    if (file.text() !== content) file.setText(content)
  }

  onContentChanged: write()
  Component.onCompleted: write()

  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.local/state/quickshell/niri-theme.kdl"
    blockLoading: true
    printErrors: false // missing on first run
  }
}
