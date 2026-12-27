import QtQuick
import "../components"
import "../data"

// Bar clock: click opens the settings dialog.
BarButton {
  property var targetScreen: null

  label: TimeService.text
  labelBold: true
  onClicked: Dialogs.toggle("settings", targetScreen)
}
