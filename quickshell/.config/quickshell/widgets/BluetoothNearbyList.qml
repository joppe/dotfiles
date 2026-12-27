import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: BluetoothService.nearby
    BluetoothNearbyItem {}
  }

  Placeholder {
    visible: BluetoothService.nearby.length === 0
    text: BluetoothService.discovering ? "Searching…" : "Press Scan to look for new devices"
  }
}
