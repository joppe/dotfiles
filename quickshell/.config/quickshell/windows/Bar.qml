import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"
import "../widgets"

// Small top bar (one per screen) with the audio and Bluetooth indicators.
Variants {
  model: Quickshell.screens

  PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
      top: true
      left: true
      right: true
    }

    margins {
      top: Sizes.xs
      left: Sizes.sm
      right: Sizes.sm
    }

    implicitHeight: 30
    color: "transparent"

    // Left: system stats island (CPU, RAM, temperature), workspaces island.
    RowLayout {
      anchors {
        left: parent.left
        verticalCenter: parent.verticalCenter
      }
      spacing: Sizes.sm

      Pill {
        RowLayout {
          spacing: Sizes.md

          CpuIndicator {}
          MemoryIndicator {}
          TemperatureIndicator {}
        }
      }

      Pill {
        visible: workspaces.workspaces.length > 0
        leftPadding: Sizes.sm
        rightPadding: Sizes.sm
        WorkspaceIndicator {
          id: workspaces
          targetScreen: bar.modelData
        }
      }
    }

    // Centre: clock island.
    Pill {
      anchors.centerIn: parent
      ClockWidget { targetScreen: bar.modelData }
    }

    // Right: status island, tray island, notifications / settings / power island (far right).
    RowLayout {
      anchors {
        right: parent.right
        verticalCenter: parent.verticalCenter
      }
      spacing: Sizes.sm

      Pill {
        RowLayout {
          spacing: Sizes.md

          NetworkIndicator { targetScreen: bar.modelData }
          AudioIndicator { targetScreen: bar.modelData }
          MicrophoneIndicator { targetScreen: bar.modelData }
          BluetoothIndicator { targetScreen: bar.modelData }
          BatteryIndicator { targetScreen: bar.modelData }
        }
      }

      // Hidden when no app has a tray icon.
      Pill {
        visible: !TrayService.empty
        TrayWidget {}
      }

      Pill {
        RowLayout {
          spacing: Sizes.md

          NotificationIndicator { targetScreen: bar.modelData }
          SettingsIndicator { targetScreen: bar.modelData }
          PowerIndicator { targetScreen: bar.modelData }
        }
      }
    }
  }
}
