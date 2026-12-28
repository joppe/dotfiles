import QtQuick
import "../components"
import "../data"
import "../settings"

// One bar per core, with a dimmed mark at the previous sample; label is total usage.
HistoryIndicator {
  icon: Icons.cpu
  values: CpuService.cores
  chart.previous: CpuService.previousCores
  label: CpuService.percent + "%"
}
