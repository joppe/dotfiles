import QtQuick
import "../components"
import "../data"
import "../settings"

// Bar bell with a dot for unread notifications.
// Click opens the history, middle click = do not disturb.
BarButton {
  property var targetScreen: null

  icon: NotificationService.doNotDisturb ? Icons.bellOff : Icons.bell
  iconColor: NotificationService.doNotDisturb ? Theme.colors.textMuted : Theme.colors.text

  onClicked: Dialogs.toggle("notifications", targetScreen)
  onMiddleClicked: NotificationService.toggleDoNotDisturb()

  Rectangle {
    visible: NotificationService.hasUnread
    anchors { right: parent.right; top: parent.top; topMargin: 2 }
    width: 6
    height: 6
    radius: 3
    color: Theme.colors.accent
  }
}
