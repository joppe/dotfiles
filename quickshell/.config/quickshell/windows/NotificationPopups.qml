import Quickshell
import Quickshell.Wayland
import QtQuick
import "../data"
import "../settings"
import "../widgets"

// Notification popups, top right below the bar, newest on top.
PanelWindow {
  id: popups

  // No `screen` set → the compositor picks the focused one when the first popup appears.
  visible: NotificationService.popups.length > 0
  anchors {
    top: true
    right: true
  }
  margins {
    top: Sizes.sm
    right: Sizes.sm
  }
  implicitWidth: 380
  implicitHeight: Math.max(1, list.implicitHeight)
  color: "transparent"

  exclusiveZone: 0 // stay below the bar
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "quickshell-notifications"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  Column {
    id: list
    width: parent.width
    spacing: Sizes.sm

    Repeater {
      // ScriptModel keeps existing popups (and their timers) when the list changes.
      model: ScriptModel { values: NotificationService.popups }

      NotificationItem {
        id: popup

        required property var modelData
        notification: modelData
        width: list.width
        onCloseClicked: NotificationService.closePopup(notification)

        NumberAnimation on opacity { from: 0; to: 1; duration: 150 }

        Timer {
          id: timeout
          interval: NotificationService.popupMs(popup.notification)
          running: !popup.critical && !popup.hovered
          onTriggered: NotificationService.expirePopup(popup.notification)
        }

        Connections {
          target: NotificationService
          function onAnnounced(notification) {
            if (notification === popup.notification && timeout.running) timeout.restart()
          }
        }
      }
    }
  }
}
