import QtQuick
import Quickshell.Bluetooth
import "../components"
import "../data"
import "../settings"

// Paired device: connect/disconnect + forget (click twice to confirm).
BluetoothDeviceRow {
  id: item

  required property BluetoothDevice modelData
  device: modelData

  property bool confirmForget: false

  TextButton {
    text: item.device.connected ? "Disconnect" : "Connect"
    primary: !item.device.connected
    enabled: !BluetoothService.isBusy(item.device)
    onClicked: BluetoothService.toggleConnection(item.device)
  }

  IconButton {
    implicitWidth: 26
    implicitHeight: 26
    icon: Icons.trash
    active: item.confirmForget
    onClicked: {
      if (item.confirmForget) BluetoothService.forget(item.device)
      else { item.confirmForget = true; resetTimer.restart() }
    }
  }

  Timer {
    id: resetTimer
    interval: 3000
    onTriggered: item.confirmForget = false
  }
}
