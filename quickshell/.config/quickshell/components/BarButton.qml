import QtQuick
import QtQuick.Layouts
import "../settings"

// Icon (+ optional label) for the bar. Left click, middle click and wheel signals.
Item {
  id: button

  property string icon: ""
  property string label: ""
  property color iconColor: Theme.colors.text
  property int maxLabelWidth: 140
  property bool labelBold: false

  signal clicked()
  signal middleClicked()
  signal wheeled(real steps)

  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    spacing: Sizes.xs

    Text {
      visible: button.icon !== ""
      text: button.icon
      color: mouse.containsMouse ? Theme.colors.accent : button.iconColor
      font.family: Fonts.family
      font.pixelSize: Fonts.barIcon
      Behavior on color { ColorAnimation { duration: 150 } }
    }

    Text {
      visible: button.label !== ""
      Layout.maximumWidth: button.maxLabelWidth
      text: button.label
      elide: Text.ElideRight
      color: button.icon === "" && mouse.containsMouse ? Theme.colors.accent : Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.fontSize
      font.bold: button.labelBold
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: e => e.button === Qt.MiddleButton ? button.middleClicked() : button.clicked()
    onWheel: e => button.wheeled(e.angleDelta.y / 120)
  }
}
