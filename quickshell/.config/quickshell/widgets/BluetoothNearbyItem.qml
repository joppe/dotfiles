import QtQuick
import Quickshell.Bluetooth
import "../components"
import "../data"

// Unpaired nearby device: pair (then trust + connect), or cancel while pairing.
BluetoothDeviceRow {
  id: item

  required property BluetoothDevice modelData
  device: modelData

  TextButton {
    text: item.device.pairing ? "Cancel" : "Pair"
    primary: !item.device.pairing
    onClicked: item.device.pairing ? BluetoothService.cancelPair(item.device)
                                   : BluetoothService.pair(item.device)
  }
}
