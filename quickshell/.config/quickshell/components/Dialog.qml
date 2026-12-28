import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../data"
import "../settings"

// Dialog-style overlay: a centred layer-shell surface above normal windows,
// with a title row (title, optional `headerItems`, close button) and scrolling content.
// Use `implicitHeight: fitHeight` for a dialog as tall as its content.
PanelWindow {
  id: dialog

  property string title: ""
  property bool open: false
  signal closeRequested()

  // Height that shows all content, as far as the screen allows.
  readonly property real fitHeight: Math.min(body.implicitHeight + header.implicitHeight + Sizes.md + Sizes.lg * 2,
                                             (screen?.height ?? 900) - 100)

  default property alias content: body.data
  property alias headerItems: headerExtras.data

  visible: open
  screen: Dialogs.screen

  // No anchors → the compositor centres the surface on the screen.
  implicitWidth: 380
  implicitHeight: 560
  color: "transparent"

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "quickshell-dialog"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

  Card {
    anchors.fill: parent
    padding: Sizes.lg

    focus: true
    Keys.onEscapePressed: dialog.closeRequested()

    ColumnLayout {
      anchors.fill: parent
      spacing: Sizes.md

      RowLayout {
        id: header
        Layout.fillWidth: true
        spacing: Sizes.sm

        Text {
          Layout.fillWidth: true
          text: dialog.title
          color: Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.heading
          font.bold: true
        }

        RowLayout {
          id: headerExtras
          spacing: Sizes.sm
        }

        IconButton {
          implicitWidth: 28
          implicitHeight: 28
          icon: Icons.close
          onClicked: dialog.closeRequested()
        }
      }

      Flickable {
        id: flick
        clip: true
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentHeight: body.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
          id: body
          width: parent.width
          spacing: Sizes.md
        }

        // Shows that there is more to scroll to.
        Rectangle {
          parent: flick
          visible: flick.contentHeight > flick.height + 1
          anchors.right: parent.right
          y: flick.visibleArea.yPosition * flick.height
          width: 4
          height: flick.visibleArea.heightRatio * flick.height
          radius: 2
          color: Theme.colors.textMuted
          opacity: 0.6
        }
      }
    }
  }
}
