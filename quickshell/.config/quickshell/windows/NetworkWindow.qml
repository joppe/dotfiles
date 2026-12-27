import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"
import "../widgets"

Dialog {
  title: "Network"
  open: Dialogs.active === "network"
  onCloseRequested: Dialogs.close()
  onOpenChanged: {
    NetworkService.setScanning(open)
    if (open) NetworkService.refreshIp()
  }

  headerItems: [
    Switch {
      visible: NetworkService.wifiDevice !== null
      checked: NetworkService.wifiEnabled
      enabled: !NetworkService.wifiBlocked
      onToggled: NetworkService.toggleWifi()
    }
  ]

  Placeholder {
    visible: !NetworkService.available
    text: "NetworkManager is not running"
  }

  SectionLabel { text: "Connection" }
  NetworkStatusCard { Layout.fillWidth: true }

  Separator { visible: NetworkService.wifiDevice !== null }
  SectionLabel {
    visible: NetworkService.wifiDevice !== null
    text: "Wi-Fi networks"
  }

  Placeholder {
    visible: NetworkService.wifiDevice !== null && !NetworkService.wifiEnabled
    text: NetworkService.wifiBlocked ? "Wi-Fi is blocked by a hardware switch" : "Wi-Fi is off"
  }

  WifiNetworkList {
    visible: NetworkService.wifiDevice !== null && NetworkService.wifiEnabled
    Layout.fillWidth: true
  }

  Separator {}

  ToggleRow {
    icon: Icons.airplane
    label: "Airplane mode"
    checked: NetworkService.airplaneMode
    onToggled: NetworkService.setAirplaneMode(!NetworkService.airplaneMode)
  }

  ListRow {
    clickable: true
    icon: Icons.settings
    title: "Advanced settings…"
    subtitle: "VPN, static IP, enterprise Wi-Fi"
    onClicked: {
      Dialogs.close()
      NetworkService.openEditor()
    }
  }
}
