import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../widgets"

Dialog {
  title: "Calendar"
  open: Dialogs.active === "calendar"
  onCloseRequested: Dialogs.close()
  onOpenChanged: if (open) month.showToday()

  implicitHeight: 360

  CalendarMonth {
    id: month
    Layout.fillWidth: true
  }
}
