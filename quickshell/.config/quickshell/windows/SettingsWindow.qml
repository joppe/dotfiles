import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"
import "../widgets"

Dialog {
  title: "Settings"
  open: Dialogs.active === "settings"
  onCloseRequested: Dialogs.close()

  implicitWidth: 560
  implicitHeight: 620

  TabBar {
    id: tabs
    model: [
      { label: "Theme", icon: Icons.palette },
      { label: "Wallpaper", icon: Icons.image },
      { label: "Display", icon: Icons.monitor }
    ]
  }

  StackLayout {
    id: pages
    Layout.fillWidth: true
    // Only as tall as the visible page, so short pages don't scroll.
    Layout.preferredHeight: children[currentIndex] ? children[currentIndex].implicitHeight : 0
    currentIndex: tabs.currentIndex

    ThemeSelector {}
    WallpaperPicker {}
    DisplaySettings {}
  }
}
