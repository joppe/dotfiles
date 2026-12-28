import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// One notification, for popups and the history. Click = the app's default action.
Rectangle {
  id: item

  required property var notification
  readonly property bool critical: NotificationService.isCritical(notification)
  readonly property alias hovered: hover.hovered
  signal closeClicked()

  implicitHeight: content.implicitHeight + Sizes.md * 2
  radius: Sizes.radiusLg
  color: Theme.colors.background
  border.width: 1
  border.color: critical ? Theme.colors.danger : Theme.colors.border

  HoverHandler { id: hover }

  // Behind the content, so buttons get their own clicks.
  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: NotificationService.activate(item.notification)
  }

  RowLayout {
    id: content
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      margins: Sizes.md
    }
    spacing: Sizes.md

    Item {
      Layout.alignment: Qt.AlignTop
      implicitWidth: 32
      implicitHeight: 32

      Image {
        id: image
        anchors.fill: parent
        source: NotificationService.iconSource(item.notification)
        sourceSize.width: 64
        sourceSize.height: 64
        fillMode: Image.PreserveAspectFit
        asynchronous: true
      }

      Text {
        visible: image.status !== Image.Ready
        anchors.centerIn: parent
        text: Icons.bell
        color: item.critical ? Theme.colors.danger : Theme.colors.accent
        font.family: Fonts.family
        font.pixelSize: 22
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: Sizes.xs

      RowLayout {
        Layout.fillWidth: true
        spacing: Sizes.sm

        Text {
          Layout.fillWidth: true
          text: [item.notification.appName, NotificationService.timeText(item.notification)].filter(t => t).join(" · ")
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Theme.colors.textMuted
          font.family: Fonts.family
          font.pixelSize: Fonts.small
        }

        IconButton {
          implicitWidth: 22
          implicitHeight: 22
          icon: Icons.close
          onClicked: item.closeClicked()
        }
      }

      Text {
        Layout.fillWidth: true
        text: item.notification.summary
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
        font.bold: true
      }

      Text {
        Layout.fillWidth: true
        visible: text !== ""
        text: item.notification.body
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 5
        elide: Text.ElideRight
        color: Theme.colors.text
        font.family: Fonts.family
        font.pixelSize: Fonts.fontSize
      }

      Flow {
        Layout.fillWidth: true
        Layout.topMargin: Sizes.xs
        visible: buttons.count > 0
        spacing: Sizes.sm

        Repeater {
          id: buttons
          model: NotificationService.buttons(item.notification)

          TextButton {
            required property var modelData
            text: modelData.text
            onClicked: {
              NotificationService.closePopup(item.notification)
              modelData.invoke()
            }
          }
        }
      }
    }
  }
}
