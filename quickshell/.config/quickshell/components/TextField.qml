import QtQuick
import "../settings"

// Themed single-line input. `password` hides the text, with an eye toggle to reveal it.
Rectangle {
  id: field

  property alias text: input.text
  property string placeholder: ""
  property bool password: false
  property bool reveal: false
  signal accepted()

  function focusInput() { input.forceActiveFocus() }

  implicitWidth: 200
  implicitHeight: 30
  radius: height / 2
  color: Theme.colors.surface
  border.width: 1
  border.color: input.activeFocus ? Theme.colors.accent : Theme.colors.border
  Behavior on border.color { ColorAnimation { duration: 150 } }

  TextInput {
    id: input
    anchors {
      fill: parent
      leftMargin: Sizes.md
      rightMargin: field.password ? 30 : Sizes.md
    }
    verticalAlignment: TextInput.AlignVCenter
    clip: true
    selectByMouse: true
    color: Theme.colors.text
    selectionColor: Theme.colors.accent
    selectedTextColor: Theme.colors.accentText
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
    echoMode: field.password && !field.reveal ? TextInput.Password : TextInput.Normal
    onAccepted: field.accepted()
  }

  Text {
    anchors.fill: input
    verticalAlignment: Text.AlignVCenter
    visible: input.text === ""
    text: field.placeholder
    color: Theme.colors.textMuted
    font: input.font
  }

  Text {
    visible: field.password
    anchors {
      right: parent.right
      rightMargin: Sizes.sm
      verticalCenter: parent.verticalCenter
    }
    text: field.reveal ? Icons.eyeOff : Icons.eye
    color: eyeMouse.containsMouse ? Theme.colors.text : Theme.colors.textMuted
    font.family: Fonts.family
    font.pixelSize: Fonts.icon

    MouseArea {
      id: eyeMouse
      anchors.fill: parent
      anchors.margins: -4
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: field.reveal = !field.reveal
    }
  }
}
