import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: Microphone.sources

    RadioRow {
      required property PwNode modelData

      label: Audio.displayName(modelData)
      sublabel: Audio.fullName(modelData)
      selected: Microphone.isDefault(modelData)
      onClicked: Microphone.setDefault(modelData)
    }
  }

  Placeholder {
    visible: Microphone.sources.length === 0
    text: "No input device"
  }
}
