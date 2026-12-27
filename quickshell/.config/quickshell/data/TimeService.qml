pragma Singleton

import Quickshell
import QtQuick

// Current time. No UI in here.
Scope {
  id: time

  property string format: "HH:mm"
  readonly property string text: Qt.formatDateTime(clock.date, format)
  readonly property date date: clock.date

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
}
