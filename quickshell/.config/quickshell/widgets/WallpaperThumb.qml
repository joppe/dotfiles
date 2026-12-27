import QtQuick
import "../data"
import "../settings"

// One wallpaper thumbnail. Click to apply.
Rectangle {
  id: thumb

  required property var modelData // { path, name }
  readonly property bool selected: modelData.path === WallpaperService.current

  implicitHeight: width * 9 / 16
  radius: Sizes.radiusMd
  color: Theme.colors.surface
  border.width: selected ? 2 : 0
  border.color: Theme.colors.accent

  Image {
    anchors.fill: parent
    anchors.margins: thumb.selected ? 3 : 0
    source: "file://" + thumb.modelData.path
    sourceSize.width: 320 // decode small: fast, and little memory
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: true
    smooth: true
    opacity: status === Image.Ready ? (mouse.containsMouse ? 0.85 : 1) : 0
    Behavior on opacity { NumberAnimation { duration: 150 } }
  }

  // Selected badge
  Rectangle {
    visible: thumb.selected
    anchors { top: parent.top; right: parent.right; margins: Sizes.xs + 2 }
    width: 20
    height: 20
    radius: 10
    color: Theme.colors.accent

    Text {
      anchors.centerIn: parent
      text: Icons.check
      color: Theme.colors.accentText
      font.family: Fonts.family
      font.pixelSize: 13
    }
  }

  // File name on hover
  Rectangle {
    visible: mouse.containsMouse
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 3 }
    height: 18
    radius: Sizes.radiusSm
    color: Qt.rgba(0, 0, 0, 0.6)

    Text {
      anchors.fill: parent
      anchors.leftMargin: Sizes.xs
      anchors.rightMargin: Sizes.xs
      verticalAlignment: Text.AlignVCenter
      text: thumb.modelData.name
      elide: Text.ElideMiddle
      color: "white"
      font.family: Fonts.family
      font.pixelSize: 10
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: WallpaperService.apply(thumb.modelData.path)
  }
}
