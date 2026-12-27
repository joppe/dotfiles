import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Big percentage, status, time left and a level bar.
ColumnLayout {
  spacing: Sizes.sm

  RowLayout {
    Layout.fillWidth: true
    spacing: Sizes.md

    Text {
      text: BatteryService.icon
      color: BatteryService.color
      font.family: Fonts.family
      font.pixelSize: 40
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0

      Text {
        text: BatteryService.percent + "%"
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: 28
        font.bold: true
      }

      Text {
        Layout.fillWidth: true
        text: BatteryService.timeText !== "" ? BatteryService.statusText + " · " + BatteryService.timeText
                                             : BatteryService.statusText
        elide: Text.ElideRight
        color: Theme.colors.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }
    }
  }

  ProgressBar {
    Layout.fillWidth: true
    value: BatteryService.percent / 100
    fillColor: BatteryService.critical ? Theme.colors.danger
             : BatteryService.low ? Theme.colors.warning
             : BatteryService.charging ? Theme.colors.success
             : Theme.colors.accent
  }
}
