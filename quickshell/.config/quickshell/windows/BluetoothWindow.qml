import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"
import "../widgets"

Dialog {
  title: "Bluetooth"
  open: Dialogs.active === "bluetooth"
  onCloseRequested: Dialogs.close()
  onOpenChanged: if (!open) BluetoothService.setScanning(false)

  headerItems: [
    Switch {
      checked: BluetoothService.enabled
      enabled: BluetoothService.available && !BluetoothService.blocked && !BluetoothService.busy
      onToggled: BluetoothService.toggleEnabled()
    }
  ]

  Placeholder {
    visible: !BluetoothService.enabled
    text: !BluetoothService.available ? "No Bluetooth adapter found"
        : BluetoothService.blocked ? "Bluetooth is blocked (rfkill)"
        : BluetoothService.busy ? "Switching…"
        : "Bluetooth is off"
  }

  ColumnLayout {
    visible: BluetoothService.enabled
    Layout.fillWidth: true
    spacing: Sizes.md

    SectionLabel { text: "Paired devices" }
    BluetoothPairedList { Layout.fillWidth: true }

    Separator {}

    RowLayout {
      Layout.fillWidth: true

      SectionLabel {
        Layout.fillWidth: true
        text: "Nearby devices"
      }

      TextButton {
        text: BluetoothService.discovering ? "Stop" : "Scan"
        primary: !BluetoothService.discovering
        onClicked: BluetoothService.toggleScanning()
      }
    }

    BluetoothNearbyList { Layout.fillWidth: true }
  }
}
