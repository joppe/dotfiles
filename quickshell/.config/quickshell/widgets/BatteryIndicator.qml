import QtQuick
import "../components"
import "../data"

// Bar icon: click opens the battery dialog.
BarButton {
  property var targetScreen: null

  visible: BatteryService.available
  icon: BatteryService.icon
  label: BatteryService.percent + "%"
  iconColor: BatteryService.color

  onClicked: Dialogs.toggle("battery", targetScreen)
}
