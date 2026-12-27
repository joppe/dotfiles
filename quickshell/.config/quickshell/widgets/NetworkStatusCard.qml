import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Current connection: name, connectivity, IP, disconnect; sign-in button for captive portals.
ColumnLayout {
  spacing: Sizes.sm

  ListRow {
    visible: NetworkService.connected
    highlighted: true
    icon: NetworkService.icon
    iconColor: NetworkService.limited ? Theme.colors.warning : Theme.colors.accent
    title: NetworkService.name
    titleBold: true
    subtitle: NetworkService.ipAddress !== ""
              ? NetworkService.connectivityText + " · " + NetworkService.ipAddress
              : NetworkService.connectivityText
    subtitleColor: NetworkService.limited ? Theme.colors.warning : Theme.colors.accent

    TextButton {
      text: "Disconnect"
      onClicked: NetworkService.disconnect()
    }
  }

  TextButton {
    visible: NetworkService.portal
    text: "Sign in to network"
    primary: true
    onClicked: NetworkService.openPortal()
  }

  Placeholder {
    visible: !NetworkService.connected
    text: NetworkService.connecting ? "Connecting…" : "Not connected"
  }
}
