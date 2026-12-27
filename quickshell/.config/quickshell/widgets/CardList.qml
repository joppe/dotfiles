import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

ColumnLayout {
  spacing: Sizes.xs

  Repeater {
    model: Cards.cards
    CardItem {}
  }

  Placeholder {
    visible: Cards.cards.length === 0
    text: "No sound cards"
  }
}
