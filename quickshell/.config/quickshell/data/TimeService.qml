pragma Singleton

import Quickshell
import QtQuick

// Current date and time. No UI in here.
Scope {
  id: time

  property string format: "ddd d MMM  HH:mm"
  readonly property string text: Qt.formatDateTime(clock.date, format)
  readonly property date date: clock.date

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
}
