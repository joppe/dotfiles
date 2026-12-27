import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../widgets"

Dialog {
  title: "Audio"
  open: Dialogs.active === "audio"
  onCloseRequested: Dialogs.close()

  SectionLabel { text: "Volume" }
  VolumeWidget { Layout.fillWidth: true }

  Separator {}

  SectionLabel { text: "Output device" }
  OutputDeviceList { Layout.fillWidth: true }

  Separator {}

  SectionLabel { text: "Devices" }
  CardList { Layout.fillWidth: true }
}
