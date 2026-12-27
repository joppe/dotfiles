import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// One Wi-Fi network. Click to connect; unknown secured networks open an inline password field.
ColumnLayout {
  id: item

  required property var modelData // WifiNetwork
  property bool expanded: false
  property string error: ""
  property bool confirmForget: false

  readonly property bool busy: modelData.stateChanging

  Layout.fillWidth: true
  spacing: Sizes.xs

  function activate() {
    error = ""
    if (NetworkService.isEnterprise(modelData) && !modelData.known) NetworkService.openEditor()
    else if (NetworkService.needsPassword(modelData)) expanded = !expanded
    else NetworkService.connect(modelData)
  }

  function submit() {
    if (password.text.length === 0) return
    error = ""
    NetworkService.connect(modelData, password.text)
    password.text = ""
    expanded = false
  }

  onExpandedChanged: if (expanded) password.focusInput()

  Connections {
    target: item.modelData
    function onConnectionFailed(reason) {
      item.error = NetworkService.failText(reason)
      if (NetworkService.needsPassword(item.modelData)) item.expanded = true
    }
  }

  ListRow {
    clickable: !item.busy
    onClicked: item.activate()

    icon: NetworkService.signalIcon(item.modelData.signalStrength)
    iconColor: item.modelData.known ? Theme.colors.text : Theme.colors.textMuted
    title: NetworkService.isSecured(item.modelData) ? item.modelData.name + "  " + Icons.lock : item.modelData.name
    subtitle: item.error !== "" ? item.error : NetworkService.statusText(item.modelData)
    subtitleColor: item.error !== "" ? Theme.colors.danger : Theme.colors.textMuted

    IconButton {
      visible: item.modelData.known
      implicitWidth: 26
      implicitHeight: 26
      icon: Icons.trash
      active: item.confirmForget
      onClicked: {
        if (item.confirmForget) NetworkService.forget(item.modelData)
        else { item.confirmForget = true; resetTimer.restart() }
      }
    }
  }

  RowLayout {
    visible: item.expanded
    Layout.fillWidth: true
    Layout.leftMargin: Sizes.xl + Sizes.sm
    Layout.rightMargin: Sizes.sm
    spacing: Sizes.xs

    TextField {
      id: password
      Layout.fillWidth: true
      password: true
      placeholder: "Password"
      onAccepted: item.submit()
    }

    TextButton {
      text: "Connect"
      primary: true
      enabled: password.text.length > 0
      onClicked: item.submit()
    }
  }

  Timer {
    id: resetTimer
    interval: 3000
    onTriggered: item.confirmForget = false
  }
}
