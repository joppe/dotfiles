import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: NetworkService.networks
    WifiNetworkItem {}
  }

  Placeholder {
    visible: NetworkService.networks.length === 0
    text: "Searching for networks…"
  }
}
