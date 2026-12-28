import QtQuick
import "../components"
import "../data"

// Bar date and time: click opens the calendar.
BarButton {
  property var targetScreen: null

  label: TimeService.text
  labelBold: true
  onClicked: Dialogs.toggle("calendar", targetScreen)
}
