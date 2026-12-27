import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: BluetoothService.paired
    BluetoothPairedItem {}
  }

  Placeholder {
    visible: BluetoothService.paired.length === 0
    text: "No paired devices"
  }
}
