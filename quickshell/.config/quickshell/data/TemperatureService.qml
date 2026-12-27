pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// CPU package temperature with cool / warm / hot zones. No UI in here.
// hwmon numbers change between boots, so the sensor is looked up by name at startup:
// coretemp "Package id 0" (Intel), k10temp/zenpower "Tctl"/"Tdie" (AMD),
// falling back to the x86_pkg_temp thermal zone.
Scope {
  id: temp

  property int interval: 2000
  property int warmAt: 70 // °C
  property int hotAt: 85  // °C

  property string sensorPath: ""
  readonly property bool available: sensorPath !== ""
  property int celsius: 0

  readonly property string zone: celsius >= hotAt ? "hot" : celsius >= warmAt ? "warm" : "cool"

  readonly property color color: zone === "hot" ? Theme.colors.danger
                               : zone === "warm" ? Theme.colors.warning
                               : Theme.colors.success

  readonly property string icon: zone === "hot" ? Icons.thermometerHigh
                               : zone === "warm" ? Icons.thermometer
                               : Icons.thermometerLow

  Process {
    running: true
    command: ["sh", "-c", `
      for h in /sys/class/hwmon/hwmon*; do
        case "$(cat "$h/name")" in coretemp|k10temp|zenpower)
          for l in "$h"/temp*_label; do
            case "$(cat "$l")" in "Package id 0"|Tctl|Tdie) echo "\${l%_label}_input"; exit;; esac
          done
          echo "$h/temp1_input"; exit;;
        esac
      done
      for z in /sys/class/thermal/thermal_zone*; do
        [ "$(cat "$z/type")" = x86_pkg_temp ] && echo "$z/temp" && exit
      done`]
    stdout: StdioCollector {
      onStreamFinished: temp.sensorPath = text.trim()
    }
  }

  FileView {
    id: sensor
    path: temp.sensorPath
    blockLoading: true
    onLoaded: temp.read()
  }

  function read() {
    const v = parseInt(sensor.text())
    if (!isNaN(v)) celsius = Math.round(v / 1000)
  }

  Timer {
    interval: temp.interval
    running: temp.available
    repeat: true
    onTriggered: { sensor.reload(); temp.read() }
  }
}
