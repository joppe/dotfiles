import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Attached displays: arrangement, on/off, and the settings of the selected one.
ColumnLayout {
  id: page

  property string picked: ""
  readonly property var enabledDisplays: DisplayService.enabledDisplays
  readonly property var selected: enabledDisplays.find(d => d.name === picked) ?? enabledDisplays[0] ?? null

  spacing: Sizes.md
  onVisibleChanged: if (visible) DisplayService.refresh()

  DisplayMap {
    visible: page.enabledDisplays.length > 0
    selected: page.selected?.name ?? ""
    onPicked: name => page.picked = name
  }

  SectionLabel { text: "Displays" }

  Repeater {
    model: DisplayService.displays

    ListRow {
      id: row
      required property var modelData

      icon: modelData.internal ? Icons.laptop : Icons.monitor
      iconColor: modelData.enabled ? Theme.colors.accent : Theme.colors.textMuted
      title: modelData.title
      titleBold: highlighted
      subtitle: [modelData.name,
                 modelData.enabled && modelData.mode ? modelData.mode.width + " × " + modelData.mode.height : "Off"].join(" · ")
      highlighted: modelData.name === page.selected?.name
      clickable: modelData.enabled
      onClicked: page.picked = modelData.name

      // The last one has to stay on.
      Switch {
        checked: row.modelData.enabled
        enabled: !DisplayService.busy && (!checked || page.enabledDisplays.length > 1)
        onToggled: DisplayService.setEnabled(row.modelData, !checked)
      }
    }
  }

  Text {
    Layout.fillWidth: true
    visible: text !== ""
    text: DisplayService.error
    wrapMode: Text.Wrap
    color: Theme.colors.danger
    font.family: Fonts.family
    font.pixelSize: Fonts.small
  }

  Separator { visible: !!page.selected }

  Loader {
    Layout.fillWidth: true
    active: !!page.selected
    visible: active
    sourceComponent: DisplayOptions { display: page.selected }
  }
}
