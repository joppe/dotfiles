import QtQuick
import QtQuick.Layouts
import "../data"
import "../settings"

RowLayout {
  spacing: Sizes.sm

  Repeater {
    model: TrayService.items
    TrayIcon {}
  }
}
