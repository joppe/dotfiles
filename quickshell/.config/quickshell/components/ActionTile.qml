import QtQuick
import QtQuick.Layouts
import "../settings"

// Big icon + label button. With `confirm`, the first click arms it ("Click again")
// and a second click within 3 s triggers it.
Rectangle {
  id: tile

  property string icon: ""
  property string label: ""
  property bool confirm: false
  property bool armed: false
  signal triggered()

  Layout.fillWidth: true
  implicitHeight: 92
  radius: Sizes.radiusLg
  opacity: enabled ? 1 : 0.35
  color: armed ? Theme.colors.danger
       : mouse.containsMouse ? Theme.colors.surfaceHover
       : Theme.colors.surface
  border.width: 1
  border.color: mouse.containsMouse && !armed ? Theme.colors.accent : "transparent"
  Behavior on color { ColorAnimation { duration: 150 } }

  ColumnLayout {
    anchors.centerIn: parent
    spacing: Sizes.xs

    Text {
      Layout.alignment: Qt.AlignHCenter
      text: tile.icon
      color: tile.armed ? Theme.colors.accentText : Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: 28
    }

    Text {
      Layout.alignment: Qt.AlignHCenter
      text: tile.armed ? "Click again" : tile.label
      color: tile.armed ? Theme.colors.accentText : Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.small
      font.bold: tile.armed
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      if (!tile.confirm || tile.armed) {
        tile.armed = false
        tile.triggered()
      } else {
        tile.armed = true
        disarm.restart()
      }
    }
  }

  Timer {
    id: disarm
    interval: 3000
    onTriggered: tile.armed = false
  }
}
