import QtQuick
import Quickshell.Bluetooth
import "../components"
import "../data"
import "../settings"

// ListRow filled in from a Bluetooth device; actions go in as children.
ListRow {
  required property BluetoothDevice device

  icon: BluetoothService.deviceIcon(device)
  iconColor: device.connected ? Theme.colors.accent : Theme.colors.textMuted
  title: device.name
  titleBold: device.connected
  subtitle: BluetoothService.statusText(device)
  subtitleColor: device.connected ? Theme.colors.accent : Theme.colors.textMuted
  highlighted: device.connected
}
