import QtQuick
import QtQuick.Layouts
import "../components"
import "../data"
import "../settings"

// One month with ISO week numbers, weeks starting on Monday, today highlighted.
ColumnLayout {
  id: calendar

  property int year: TimeService.date.getFullYear()
  property int month: TimeService.date.getMonth() // 0..11

  readonly property var today: TimeService.date
  readonly property bool showsToday: year === today.getFullYear() && month === today.getMonth()

  // Six weeks of dates; always six, so the height stays the same.
  readonly property var weeks: {
    const offset = (new Date(year, month, 1).getDay() + 6) % 7 // days since Monday
    return Array.from({ length: 6 }, (_, w) =>
      Array.from({ length: 7 }, (_, d) => new Date(year, month, 1 - offset + w * 7 + d)))
  }

  function show(date) {
    year = date.getFullYear()
    month = date.getMonth()
  }
  function showToday() { show(today) }
  function move(months) { show(new Date(year, month + months, 1)) }

  // ISO 8601: a week belongs to the year of its Thursday.
  function weekNumber(monday) {
    const thursday = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + 3)
    const dayOfYear = Math.round((Date.UTC(thursday.getFullYear(), thursday.getMonth(), thursday.getDate())
                                - Date.UTC(thursday.getFullYear(), 0, 1)) / 86400000)
    return Math.floor(dayOfYear / 7) + 1
  }

  spacing: Sizes.md

  component Cell: Text {
    Layout.fillWidth: true
    Layout.preferredWidth: 1 // equal columns
    Layout.preferredHeight: 32
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    color: Theme.colors.textMuted
    font.family: Fonts.family
    font.pixelSize: Fonts.small
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Sizes.xs

    Text {
      Layout.fillWidth: true
      text: Qt.formatDate(new Date(calendar.year, calendar.month, 1), "MMMM yyyy")
      color: Theme.colors.text
      font.family: Fonts.family
      font.pixelSize: Fonts.heading
    }

    TextButton {
      visible: !calendar.showsToday
      text: "Today"
      onClicked: calendar.showToday()
    }

    IconButton {
      implicitWidth: 28
      implicitHeight: 28
      icon: Icons.previous
      onClicked: calendar.move(-1)
    }

    IconButton {
      implicitWidth: 28
      implicitHeight: 28
      icon: Icons.next
      onClicked: calendar.move(1)
    }
  }

  GridLayout {
    Layout.fillWidth: true
    columns: 8
    columnSpacing: 0
    rowSpacing: 0

    Repeater {
      model: ["Wk", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
      Cell {
        required property string modelData
        text: modelData
      }
    }

    // Per week: the week number, then seven days.
    Repeater {
      model: 6 * 8

      Cell {
        id: cell

        required property int index
        readonly property var week: calendar.weeks[Math.floor(index / 8)]
        readonly property bool isWeekNumber: index % 8 === 0
        readonly property var date: week[Math.max(0, index % 8 - 1)]
        readonly property bool isToday: !isWeekNumber && date.toDateString() === calendar.today.toDateString()

        text: isWeekNumber ? calendar.weekNumber(week[0]) : date.getDate()
        color: isToday ? Theme.colors.accentText
             : !isWeekNumber && date.getMonth() === calendar.month ? Theme.colors.text
             : Theme.colors.textMuted
        opacity: !isWeekNumber && date.getMonth() !== calendar.month && !isToday ? 0.5 : 1
        font.pixelSize: isWeekNumber ? Fonts.small : Fonts.fontSize
        font.bold: isToday

        Rectangle {
          z: -1
          visible: cell.isToday
          anchors.centerIn: parent
          width: 28
          height: 28
          radius: 14
          color: Theme.colors.accent
        }
      }
    }
  }
}
