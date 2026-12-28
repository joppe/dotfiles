import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"
import "../widgets"

Dialog {
  title: "Notifications"
  open: Dialogs.active === "notifications"
  onCloseRequested: Dialogs.close()

  implicitWidth: 420
  implicitHeight: 620

  headerItems: [
    TextButton {
      visible: NotificationService.history.length > 0
      text: "Clear all"
      onClicked: NotificationService.clear()
    }
  ]

  ToggleRow {
    icon: Icons.bellOff
    label: "Do not disturb"
    checked: NotificationService.doNotDisturb
    onToggled: NotificationService.toggleDoNotDisturb()
  }

  Separator {}

  Placeholder {
    visible: NotificationService.history.length === 0
    text: "No notifications"
  }

  Repeater {
    model: ScriptModel { values: NotificationService.history }

    NotificationItem {
      required property var modelData
      notification: modelData
      Layout.fillWidth: true
      onCloseClicked: NotificationService.remove(notification)
    }
  }
}
