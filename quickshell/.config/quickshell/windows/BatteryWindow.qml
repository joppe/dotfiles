import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../widgets"

Dialog {
  title: "Battery"
  open: Dialogs.active === "battery"
  onCloseRequested: Dialogs.close()
  onOpenChanged: if (open) BatteryService.refreshSysfs()

  BatteryOverview { Layout.fillWidth: true }
  BatteryDetails { Layout.fillWidth: true }

  Separator { visible: BatteryService.profilesAvailable }
  SectionLabel { visible: BatteryService.profilesAvailable; text: "Power profile" }
  PowerProfileSelector {
    visible: BatteryService.profilesAvailable
    Layout.fillWidth: true
  }

  Separator {}

  SectionLabel { text: "Other devices" }
  BatteryDeviceList { Layout.fillWidth: true }
}
