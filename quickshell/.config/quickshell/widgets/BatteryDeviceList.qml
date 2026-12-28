import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../components"
import "../data"
import "../settings"

// Batteries of other devices UPower knows about (mouse, keyboard, headphones...).
ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: BatteryService.otherDevices

    RowLayout {
      required property UPowerDevice modelData
      readonly property int pct: Math.round(modelData.percentage * 100)
      readonly property bool rough: modelData.nativePath in BatteryService.roughLevels

      Layout.fillWidth: true
      Layout.leftMargin: Sizes.sm
      Layout.rightMargin: Sizes.sm
      spacing: Sizes.sm

      Text {
        Layout.preferredWidth: 22
        horizontalAlignment: Text.AlignHCenter
        text: BatteryService.deviceIcon(parent.modelData)
        color: Theme.colors.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.icon
      }

      Text {
        Layout.fillWidth: true
        text: BatteryService.deviceName(parent.modelData)
        elide: Text.ElideRight
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }

      // No bar for a rough level: there is no exact value to draw.
      ProgressBar {
        visible: !parent.rough
        Layout.preferredWidth: 60
        implicitHeight: 6
        value: parent.pct / 100
        fillColor: parent.pct <= BatteryService.lowLevel ? Theme.colors.warning : Theme.colors.accent
      }

      Text {
        Layout.minimumWidth: 40
        horizontalAlignment: Text.AlignRight
        text: BatteryService.levelText(parent.modelData)
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }
    }
  }

  Placeholder {
    visible: BatteryService.otherDevices.length === 0
    text: "No other devices report a battery"
  }
}
