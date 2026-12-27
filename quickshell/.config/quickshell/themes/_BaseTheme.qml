import QtQuick

// Base for all themes. Not a theme itself: files starting with "_" are skipped by the picker.
// Declares every semantic colour role used by the UI. Themes extend this (`BaseTheme { ... }`,
// the name comes from themes/qmldir) and override what they need; anything left out falls
// back to these neutral defaults.
QtObject {
  property string name: "" // shown in the picker; defaults to the file name

  property color background: "#1e1e1e"
  property color surface: "#2a2a2a"
  property color surfaceHover: "#363636"
  property color border: "#444444"
  property color text: "#e0e0e0"
  property color textMuted: "#a0a0a0"
  property color accent: "#4a90e2"
  property color accentText: "#1e1e1e"
  property color danger: "#e05555"
  property color warning: "#e0b055"
  property color success: "#55c080"
  property color track: "#2a2a2a"
}
