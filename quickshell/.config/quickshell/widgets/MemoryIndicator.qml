import QtQuick
import "../components"
import "../data"
import "../settings"

// RAM moves slowly, so show how full it is now rather than its history.
RingIndicator {
  icon: Icons.memory
  value: MemoryService.usage
  label: MemoryService.percent + "%"
  warnAt: 0.8
  dangerAt: 0.95
}
