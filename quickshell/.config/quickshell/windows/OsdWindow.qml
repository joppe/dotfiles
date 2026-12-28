import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Volume / microphone / brightness popup near the bottom of the focused screen. Fades out, ignores the mouse.
PanelWindow {
  id: osd

  // No `screen` set → the compositor picks the focused one each time the popup appears.
  visible: OsdService.open || panel.opacity > 0
  anchors.bottom: true
  margins.bottom: 80
  implicitWidth: 260
  implicitHeight: 48
  color: "transparent"

  mask: Region {} // click-through
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "quickshell-osd"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  Rectangle {
    id: panel
    anchors.fill: parent
    radius: height / 2
    color: Theme.colors.background
    border.color: Theme.colors.border
    border.width: 1

    opacity: OsdService.open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 150 } }

    RowLayout {
      anchors {
        fill: parent
        leftMargin: Sizes.lg
        rightMargin: Sizes.lg
      }
      spacing: Sizes.md

      Text {
        Layout.preferredWidth: 20 // icons differ in width; keep the bar in place
        horizontalAlignment: Text.AlignHCenter
        text: OsdService.icon
        color: OsdService.muted ? Theme.colors.danger : Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.icon
      }

      ProgressBar {
        Layout.fillWidth: true
        value: Math.min(1, OsdService.value)
        fillColor: OsdService.muted ? Theme.colors.textMuted : Theme.colors.accent
      }

      Text {
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
        text: OsdService.percent + "%"
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }
    }
  }
}
