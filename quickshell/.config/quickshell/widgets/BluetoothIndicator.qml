import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar icon: click opens the Bluetooth dialog, middle click = power on/off.
BarButton {
  property var targetScreen: null

  readonly property var connected: BluetoothService.connected

  // Mice and keyboards are always connected, so they are not worth a label.
  readonly property var named: connected.filter(d => !BluetoothService.isMouseOrKeyboard(d))

  icon: BluetoothService.statusIcon
  label: named.length === 1 ? named[0].name
       : named.length > 1 ? named.length.toString()
       : ""
  iconColor: !BluetoothService.enabled ? Theme.colors.textMuted
           : connected.length > 0 ? Theme.colors.accent
           : Theme.colors.text

  onClicked: Dialogs.toggle("bluetooth", targetScreen)
  onMiddleClicked: BluetoothService.toggleEnabled()
}
