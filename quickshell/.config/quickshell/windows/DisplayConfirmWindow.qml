import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Asks whether a display change worked out. No answer (or closing it) undoes the change.
Dialog {
  title: "Keep these display settings?"
  open: DisplayService.confirming
  onCloseRequested: DisplayService.revert()

  screen: null // the focused one
  implicitWidth: 420
  implicitHeight: fitHeight
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Placeholder {
    text: "Going back to the previous settings in " + DisplayService.secondsLeft
        + (DisplayService.secondsLeft === 1 ? " second." : " seconds.")
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Sizes.sm
    enabled: !DisplayService.busy

    Item { Layout.fillWidth: true }

    TextButton {
      text: "Revert"
      onClicked: DisplayService.revert()
    }

    TextButton {
      text: "Keep"
      primary: true
      onClicked: DisplayService.keep()
    }
  }
}
