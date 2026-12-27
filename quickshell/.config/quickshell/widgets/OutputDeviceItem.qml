import QtQuick
import Quickshell.Services.Pipewire
import "../components"
import "../data"

RadioRow {
  required property PwNode modelData

  label: Audio.displayName(modelData)
  selected: Audio.isDefault(modelData)
  onClicked: Audio.setDefaultSink(modelData)
}
