import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: Audio.sinks
    OutputDeviceItem {}
  }

  Placeholder {
    visible: Audio.sinks.length === 0
    text: "No output device"
  }
}
