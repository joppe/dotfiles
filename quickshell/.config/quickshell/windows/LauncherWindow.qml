import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Application launcher: type to search, Up/Down (or Tab) to select, Enter to launch, Escape to close.
// Opened with `qs ipc call dialogs toggle launcher`.
PanelWindow {
  id: window

  readonly property bool open: Dialogs.active === "launcher"

  visible: open
  screen: null // the focused one

  // No anchors → the compositor centres the surface on the screen.
  implicitWidth: 560
  implicitHeight: 460
  color: "transparent"

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "quickshell-launcher"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  function launch(app) {
    if (!app) return
    Dialogs.close()
    LauncherService.launch(app)
  }

  // Start every search from scratch, ready to type.
  onOpenChanged: {
    search.text = ""
    list.currentIndex = 0
    list.positionViewAtBeginning()
    if (open) search.focusInput()
  }

  Card {
    anchors.fill: parent
    padding: Sizes.lg

    ColumnLayout {
      anchors.fill: parent
      spacing: Sizes.md

      TextField {
        id: search
        Layout.fillWidth: true
        implicitHeight: 38
        placeholder: "Search apps"
        onTextChanged: LauncherService.query = text
        onAccepted: window.launch(list.model[list.currentIndex])

        Keys.onEscapePressed: Dialogs.close()
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onBacktabPressed: list.decrementCurrentIndex()
        Keys.onTabPressed: list.incrementCurrentIndex()
      }

      ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationWraps: true
        highlightMoveDuration: 0
        model: LauncherService.results
        onModelChanged: currentIndex = 0 // the best match

        delegate: ListRow {
          required property var modelData

          width: ListView.view.width
          image: LauncherService.iconFor(modelData)
          icon: image ? "" : Icons.application
          title: modelData.name
          titleBold: highlighted
          subtitle: modelData.genericName || modelData.comment
          highlighted: ListView.isCurrentItem
          clickable: true
          onClicked: window.launch(modelData)
        }

        Placeholder {
          visible: list.count === 0
          anchors.centerIn: parent
          text: "No apps found"
        }
      }
    }
  }
}
