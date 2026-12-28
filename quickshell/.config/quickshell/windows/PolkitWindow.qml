import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Password prompt for apps that need admin rights. Closing it cancels the request.
Dialog {
  id: dialog

  title: "Authentication required"
  open: PolkitService.active
  onCloseRequested: PolkitService.cancel()

  screen: null // the focused one
  implicitWidth: 420
  implicitHeight: 250
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  function submit() {
    if (!PolkitService.canRespond || password.text === "") return
    PolkitService.submit(password.text)
    password.text = ""
  }

  // Never keep a typed password around, and be ready to type when asked for one.
  onOpenChanged: {
    password.text = ""
    password.reveal = false
    if (open) password.focusInput()
  }

  Connections {
    target: PolkitService
    function onCanRespondChanged() { if (PolkitService.canRespond) password.focusInput() }
  }

  Text {
    Layout.fillWidth: true
    text: PolkitService.message
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    maximumLineCount: 3
    elide: Text.ElideRight
    color: Theme.colors.text
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
  }

  Placeholder {
    text: [PolkitService.user, PolkitService.actionId].filter(t => t).join(" · ")
    textFormat: Text.PlainText
    font.pixelSize: Fonts.small
  }

  TextField {
    id: password
    Layout.fillWidth: true
    enabled: PolkitService.canRespond
    opacity: enabled ? 1 : 0.5
    password: !PolkitService.responseVisible
    placeholder: PolkitService.canRespond ? PolkitService.prompt || "Password" : "Password not needed yet"
    onAccepted: dialog.submit()
  }

  Text {
    Layout.fillWidth: true
    text: PolkitService.status
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    color: PolkitService.isError ? Theme.colors.danger : Theme.colors.textMuted
    font.family: Fonts.family
    font.pixelSize: Fonts.small
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Sizes.sm

    Item { Layout.fillWidth: true }

    TextButton {
      text: "Cancel"
      onClicked: PolkitService.cancel()
    }

    TextButton {
      text: "Authenticate"
      primary: true
      enabled: PolkitService.canRespond && password.text !== ""
      onClicked: dialog.submit()
    }
  }
}
