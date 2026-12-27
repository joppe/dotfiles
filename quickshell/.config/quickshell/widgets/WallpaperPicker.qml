import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  id: picker

  property int columns: 3

  spacing: Sizes.sm

  SectionLabel { text: "Scaling" }

  SegmentedControl {
    current: WallpaperService.mode
    model: WallpaperService.modes.map(m => ({ label: m.charAt(0).toUpperCase() + m.slice(1), value: m }))
    onSelected: value => WallpaperService.setMode(value)
  }

  SectionLabel {
    Layout.topMargin: Sizes.sm
    text: "Wallpaper"
  }

  GridLayout {
    id: grid
    Layout.fillWidth: true
    columns: picker.columns
    columnSpacing: Sizes.sm
    rowSpacing: Sizes.sm

    Repeater {
      model: WallpaperService.images

      WallpaperThumb {
        // Fixed column width, so a folder with only a few images doesn't stretch them.
        Layout.preferredWidth: Math.floor((picker.width - grid.columnSpacing * (picker.columns - 1)) / picker.columns)
      }
    }
  }

  Placeholder {
    visible: WallpaperService.images.length === 0
    text: "No images found in " + WallpaperService.directory
  }

  Placeholder {
    text: WallpaperService.directory + "  (change in config.json)"
    font.pixelSize: Fonts.small
    elide: Text.ElideMiddle
    wrapMode: Text.NoWrap
  }
}
