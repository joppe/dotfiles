import QtQuick
import "../components"
import "../data"

// Bar icon: click opens the network dialog, middle click = Wi-Fi on/off.
BarButton {
  property var targetScreen: null

  visible: NetworkService.available
  icon: NetworkService.icon
  iconColor: NetworkService.color

  onClicked: Dialogs.toggle("network", targetScreen)
  onMiddleClicked: NetworkService.toggleWifi()
}
