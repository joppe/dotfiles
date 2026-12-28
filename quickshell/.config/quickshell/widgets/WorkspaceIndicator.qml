import QtQuick
import "../data"
import "../settings"

// One dot per workspace on this screen; click to switch.
// Active = wide and accent, urgent = warning, empty = faint.
Row {
  id: indicator

  property var targetScreen: null
  readonly property var workspaces: targetScreen ? WorkspaceService.forOutput(targetScreen.name) : []

  Repeater {
    model: indicator.workspaces.length // a count, so dots are kept and can animate

    Item {
      id: dot

      required property int index
      readonly property var workspace: indicator.workspaces[index] ?? null
      readonly property bool active: workspace?.is_active ?? false
      readonly property bool urgent: workspace?.is_urgent ?? false
      readonly property bool empty: (workspace?.active_window_id ?? null) === null

      // Larger than the visible dot, so it is easy to click.
      implicitWidth: mark.width + Sizes.sm
      implicitHeight: 22

      Rectangle {
        id: mark
        anchors.centerIn: parent
        width: dot.active ? 20 : 8
        height: 8
        radius: height / 2
        color: mouse.containsMouse && !dot.active ? Theme.colors.text
             : dot.active ? Theme.colors.accent
             : dot.urgent ? Theme.colors.warning
             : dot.empty ? Theme.colors.border
             : Theme.colors.textMuted

        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (dot.workspace) WorkspaceService.focus(dot.workspace)
      }
    }
  }
}
