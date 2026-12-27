import QtQuick

// Fixed-length rolling list of samples, oldest first, newest last.
// Starts filled with zeros so charts keep a constant width.
QtObject {
  id: history

  property int length: 10
  property var values: Array(length).fill(0)
  readonly property real latest: values.length > 0 ? values[values.length - 1] : 0

  function push(value) {
    values = values.concat([value]).slice(-length)
  }

  onLengthChanged: values = Array(Math.max(0, length - values.length)).fill(0).concat(values).slice(-length)
}
