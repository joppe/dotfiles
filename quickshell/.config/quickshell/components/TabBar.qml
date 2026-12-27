import QtQuick
import QtQuick.Layouts
import "../settings"

// Horizontal tabs. model: [{ label, icon }]; pair with a StackLayout on currentIndex.
RowLayout {
  id: tabs

  property var model: []
  property int currentIndex: 0

  Layout.fillWidth: true
  spacing: Sizes.xs

  Repeater {
    model: tabs.model

    Rectangle {
      id: tab

      required property var modelData
      required property int index
      readonly property bool active: index === tabs.currentIndex

      implicitWidth: content.implicitWidth + Sizes.md * 2
      implicitHeight: 30
      radius: height / 2
      color: active ? Theme.colors.accent
           : mouse.containsMouse ? Theme.colors.surfaceHover
           : Theme.colors.surface
      Behavior on color { ColorAnimation { duration: 150 } }

      RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: Sizes.xs

        Text {
          visible: !!tab.modelData.icon
          text: tab.modelData.icon ?? ""
          color: tab.active ? Theme.colors.accentText : Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.fontSize + 2
        }

        Text {
          text: tab.modelData.label
          color: tab.active ? Theme.colors.accentText : Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.small
          font.bold: tab.active
        }
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tabs.currentIndex = tab.index
      }
    }
  }

  Item { Layout.fillWidth: true }
}
