import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../widgets"

Dialog {
  id: dialog

  title: "Power"
  open: Dialogs.active === "power"
  onCloseRequested: Dialogs.close()

  implicitHeight: 290

  SessionActions {
    Layout.fillWidth: true
    onDone: Dialogs.close()
  }
}
