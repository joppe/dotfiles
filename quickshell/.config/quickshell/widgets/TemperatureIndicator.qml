import QtQuick
import QtQuick.Layouts
import "../data"
import "../settings"

// Thermometer icon + °C, coloured by zone (cool / warm / hot).
RowLayout {
  visible: TemperatureService.available
  spacing: Sizes.xs

  Text {
    text: TemperatureService.icon
    color: TemperatureService.color
    font.family: Fonts.family
    font.pixelSize: Fonts.barIcon
    Behavior on color { ColorAnimation { duration: 300 } }
  }

  Text {
    text: TemperatureService.celsius + "°C"
    color: TemperatureService.color
    font.family: Fonts.family
    font.pixelSize: Fonts.fontSize
    Behavior on color { ColorAnimation { duration: 300 } }
  }
}
