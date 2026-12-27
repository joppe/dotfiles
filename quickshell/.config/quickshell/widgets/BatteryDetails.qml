import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Power draw, energy, health, cycles, charge limit.
ColumnLayout {
  spacing: Sizes.xs

  StatRow {
    visible: BatteryService.watts > 0
    label: BatteryService.charging ? "Charging rate" : "Power draw"
    value: BatteryService.watts.toFixed(1) + " W"
  }

  StatRow {
    label: "Energy"
    value: BatteryService.energy.toFixed(1) + " / " + BatteryService.energyFull.toFixed(1) + " Wh"
  }

  StatRow {
    visible: BatteryService.health >= 0
    label: "Health"
    value: BatteryService.health.toFixed(1) + "%"
    valueColor: BatteryService.health < 70 ? Theme.colors.warning : Theme.colors.text
  }

  StatRow {
    visible: BatteryService.cycles >= 0
    label: "Charge cycles"
    value: BatteryService.cycles.toString()
  }

  StatRow {
    visible: BatteryService.hasChargeLimit
    label: "Charge limit"
    value: BatteryService.chargeStart >= 0 ? BatteryService.chargeStart + "–" + BatteryService.chargeEnd + "%"
                                           : BatteryService.chargeEnd + "%"
  }
}
