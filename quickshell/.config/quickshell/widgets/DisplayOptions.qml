import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// Settings of one enabled display.
ColumnLayout {
  id: options

  required property var display
  readonly property var mode: display.mode
  readonly property var other: DisplayService.enabledDisplays.find(d => d.name !== display.name) ?? null
  property bool choosing: false // resolution list unfolded

  // One mode per resolution, the fastest. Tiny ones are left out.
  readonly property var resolutions: {
    const best = {}
    for (const m of display.modes) {
      const size = m.width + "×" + m.height
      if (m.height >= 720 && m.rate > (best[size]?.rate ?? 0)) best[size] = m
    }
    return Object.values(best).sort((a, b) => b.width * b.height - a.width * a.height)
  }
  readonly property var rates: display.modes
    .filter(m => m.width === mode?.width && m.height === mode?.height)
    .sort((a, b) => b.rate - a.rate)
  readonly property var scales: [...new Set([1, 1.25, 1.5, 1.75, 2, display.scale])].sort((a, b) => a - b)

  spacing: Sizes.sm
  enabled: !DisplayService.busy

  SectionLabel { text: "Scale" }

  SegmentedControl {
    model: options.scales.map(s => ({ label: Math.round(s * 100) + "%", value: s }))
    current: options.display.scale
    onSelected: scale => { if (scale !== current) DisplayService.setScale(options.display, scale) }
  }

  SectionLabel { text: "Resolution" }

  ListRow {
    title: options.mode ? options.mode.width + " × " + options.mode.height : "Unknown"
    subtitle: options.resolutions.length > 1 ? "" : "The only one this display supports"
    clickable: options.resolutions.length > 1
    highlighted: true
    onClicked: options.choosing = !options.choosing

    Text {
      visible: options.resolutions.length > 1
      text: Icons.next
      rotation: options.choosing ? 90 : 0
      color: Theme.colors.textMuted
      font.family: Fonts.family
      font.pixelSize: Fonts.icon
    }
  }

  Repeater {
    model: options.choosing ? options.resolutions : []

    RadioRow {
      required property var modelData
      label: modelData.width + " × " + modelData.height
      selected: modelData.width === options.mode?.width && modelData.height === options.mode?.height
      onClicked: if (!selected) DisplayService.setMode(options.display, modelData)
    }
  }

  SectionLabel {
    visible: options.rates.length > 1
    text: "Refresh rate"
  }

  SegmentedControl {
    visible: options.rates.length > 1
    model: options.rates.map(m => ({ label: Math.round(m.rate / 10) / 100 + " Hz", value: m.key }))
    current: options.mode?.key
    onSelected: key => {
      if (key !== current) DisplayService.setMode(options.display, options.rates.find(m => m.key === key))
    }
  }

  SectionLabel {
    visible: !!options.other
    text: "Position relative to " + (options.other?.title ?? "")
  }

  SegmentedControl {
    visible: !!options.other
    model: ["left", "right", "above", "below"].map(s => ({ label: s[0].toUpperCase() + s.slice(1), value: s }))
    current: options.other ? DisplayService.sideOf(options.display, options.other) : ""
    onSelected: side => { if (side !== current) DisplayService.place(options.display, side, options.other) }
  }

  SectionLabel {
    visible: options.display.internal && BrightnessService.available
    text: "Brightness"
  }

  RowLayout {
    visible: options.display.internal && BrightnessService.available
    spacing: Sizes.md

    Text {
      text: BrightnessService.icon
      color: Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.icon
    }

    Slider {
      Layout.fillWidth: true
      value: BrightnessService.value
      onMoved: v => BrightnessService.set(v)
    }

    Text {
      Layout.preferredWidth: 40
      horizontalAlignment: Text.AlignRight
      text: BrightnessService.percent + "%"
      color: Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.fontSize
    }
  }
}
