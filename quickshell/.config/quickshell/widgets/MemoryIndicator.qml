import QtQuick
import "../components"
import "../data"
import "../settings"

HistoryIndicator {
  icon: Icons.memory
  values: MemoryService.history
  label: MemoryService.percent + "%"
  chart.warnAt: 0.8
  chart.dangerAt: 0.95
}
