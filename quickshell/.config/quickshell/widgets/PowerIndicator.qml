import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon: click opens the power dialog.
BarButton {
  property var targetScreen: null

  icon: Icons.power
  onClicked: Dialogs.toggle("power", targetScreen)
}
