import QtQuick
import QtQuick.Layouts
import "../settings"

// Muted text for empty / unavailable states.
Text {
  Layout.fillWidth: true
  wrapMode: Text.WordWrap
  color: Theme.colors.textMuted
  font.family: Fonts.family
  font.pixelSize: Fonts.fontSize
}
