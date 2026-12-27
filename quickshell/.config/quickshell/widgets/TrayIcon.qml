import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../data"
import "../settings"

// One tray icon. Left click = activate (or menu for menu-only apps),
// right click = app menu, middle click = secondary action, wheel = scroll.
Item {
  id: trayIcon

  required property SystemTrayItem modelData
  property int size: Fonts.barIcon + 2

  implicitWidth: size
  implicitHeight: size

  Image {
    anchors.fill: parent
    source: TrayService.iconSource(trayIcon.modelData)
    sourceSize.width: trayIcon.size * 2
    sourceSize.height: trayIcon.size * 2
    smooth: true
    opacity: mouse.containsMouse ? 0.75 : 1
  }

  // Attention dot
  Rectangle {
    visible: trayIcon.modelData.status === Status.NeedsAttention
    anchors { right: parent.right; top: parent.top }
    width: 6
    height: 6
    radius: 3
    color: Theme.colors.danger
  }

  function showMenu() {
    if (!modelData.hasMenu) return
    const window = QsWindow.window
    const p = trayIcon.mapToItem(window.contentItem, 0, trayIcon.height + Sizes.sm)
    modelData.display(window, p.x, p.y)
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    onClicked: e => {
      if (e.button === Qt.RightButton || (e.button === Qt.LeftButton && trayIcon.modelData.onlyMenu))
        trayIcon.showMenu()
      else if (e.button === Qt.MiddleButton)
        trayIcon.modelData.secondaryActivate()
      else
        trayIcon.modelData.activate()
    }

    onWheel: e => trayIcon.modelData.scroll(e.angleDelta.y / 120, false)
  }
}
