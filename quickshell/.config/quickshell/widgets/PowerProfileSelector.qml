import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  SegmentedControl {
    current: BatteryService.profile
    model: [
      { label: "Power saver", value: PowerProfile.PowerSaver },
      { label: "Balanced", value: PowerProfile.Balanced }
    ].concat(BatteryService.hasPerformance ? [{ label: "Performance", value: PowerProfile.Performance }] : [])
    onSelected: value => BatteryService.setProfile(value)
  }

  Placeholder {
    visible: BatteryService.degradation !== ""
    text: "Performance limited: " + BatteryService.degradation
    font.pixelSize: Fonts.small
  }
}
