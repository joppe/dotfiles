import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon: click opens the settings dialog.
BarButton {
  property var targetScreen: null

  icon: Icons.settings
  onClicked: Dialogs.toggle("settings", targetScreen)
}
