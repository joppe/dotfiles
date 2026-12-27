import QtQuick
import "../components"
import "../data"
import "../settings"

HistoryIndicator {
  icon: Icons.cpu
  values: CpuService.history
  label: CpuService.percent + "%"
}
