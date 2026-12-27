import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// One sound card; click to expand and choose its profile.
ColumnLayout {
  id: cardItem

  required property var modelData
  property bool expanded: false

  Layout.fillWidth: true
  spacing: Sizes.xs

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: header.implicitHeight + Sizes.sm * 2
    radius: Sizes.radiusMd
    color: headerMouse.containsMouse || cardItem.expanded ? Theme.colors.surface : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }

    RowLayout {
      id: header
      anchors {
        left: parent.left
        right: parent.right
        verticalCenter: parent.verticalCenter
        leftMargin: Sizes.sm
        rightMargin: Sizes.sm
      }
      spacing: Sizes.sm

      Text {
        text: cardItem.expanded ? "\u25be" : "\u25b8"
        color: Theme.colors.textMuted
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        Text {
          Layout.fillWidth: true
          text: cardItem.modelData.description
          elide: Text.ElideRight
          color: Theme.colors.text
          font.family: Fonts.family
          font.pixelSize: Fonts.fontSize
        }

        Text {
          Layout.fillWidth: true
          text: Cards.profileDescription(cardItem.modelData, cardItem.modelData.activeProfile)
          elide: Text.ElideRight
          color: cardItem.modelData.activeProfile === "off" ? Theme.colors.danger : Theme.colors.textMuted
          font.family: Fonts.family
          font.pixelSize: Fonts.small
        }
      }
    }

    MouseArea {
      id: headerMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: cardItem.expanded = !cardItem.expanded
    }
  }

  ColumnLayout {
    Layout.fillWidth: true
    Layout.leftMargin: Sizes.lg
    visible: cardItem.expanded
    spacing: Sizes.xs

    Repeater {
      model: cardItem.modelData.profiles

      RadioRow {
        required property var modelData

        label: modelData.description
        sublabel: modelData.sinks + " out · " + modelData.sources + " in"
        selected: modelData.name === cardItem.modelData.activeProfile
        enabled: modelData.available
        onClicked: Cards.setProfile(cardItem.modelData.name, modelData.name)
      }
    }
  }
}
