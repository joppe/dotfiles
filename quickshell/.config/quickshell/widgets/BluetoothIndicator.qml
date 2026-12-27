import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon: click opens the Bluetooth dialog, middle click = power on/off.
BarButton {
  property var targetScreen: null

  readonly property var connected: BluetoothService.connected

  icon: BluetoothService.statusIcon
  label: connected.length === 1 ? connected[0].name
       : connected.length > 1 ? connected.length.toString()
       : ""
  iconColor: !BluetoothService.enabled ? Theme.colors.textMuted
           : connected.length > 0 ? Theme.colors.accent
           : Theme.colors.text

  onClicked: Dialogs.toggle("bluetooth", targetScreen)
  onMiddleClicked: BluetoothService.toggleEnabled()
}
