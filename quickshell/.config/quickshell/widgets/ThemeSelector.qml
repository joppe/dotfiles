import QtQuick
import QtQuick.Layouts
import "../components"
import "../settings"

ColumnLayout {
  spacing: Sizes.sm

  SectionLabel { text: "Theme" }

  Repeater {
    model: Theme.themes
    ThemeCard {}
  }

  Placeholder {
    text: "Add a .qml file to themes/ (extending BaseTheme) to create a new theme."
    font.pixelSize: Fonts.small
  }
}
