import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Grid of session actions; emits done() after one runs (so the dialog can close).
GridLayout {
  id: grid

  signal done()

  columns: 3
  columnSpacing: Sizes.sm
  rowSpacing: Sizes.sm

  Repeater {
    model: SessionService.actions

    ActionTile {
      required property var modelData

      Layout.preferredWidth: 1 // equal columns
      icon: modelData.icon
      label: modelData.label
      confirm: modelData.confirm
      enabled: modelData.available
      onTriggered: {
        grid.done()
        SessionService.run(modelData.id)
      }
    }
  }
}
