pragma Singleton
import QtQuick

// Nerd Font (Material Design) glyphs, in one place so an icon set can be swapped.
QtObject {
  function glyph(cp) { return String.fromCodePoint(cp) }

  // general
  readonly property string close: glyph(0xF0156)
  readonly property string trash: glyph(0xF0A7A)
  readonly property string lock: glyph(0xF033E)
  readonly property string eye: glyph(0xF0208)
  readonly property string eyeOff: glyph(0xF0209)
  readonly property string settings: glyph(0xF0493)
  readonly property string airplane: glyph(0xF001D)
  readonly property string palette: glyph(0xF03D8)
  readonly property string image: glyph(0xF02E9)
  readonly property string check: glyph(0xF012C)
  readonly property string previous: glyph(0xF0141)
  readonly property string next: glyph(0xF0142)
  readonly property string application: glyph(0xF08C6)

  // volume
  readonly property string volumeOff: glyph(0xF0581)
  readonly property string volumeLow: glyph(0xF057F)
  readonly property string volumeMedium: glyph(0xF0580)
  readonly property string volumeHigh: glyph(0xF057E)

  // notifications
  readonly property string bell: glyph(0xF009A)
  readonly property string bellOff: glyph(0xF009B)

  // microphone
  readonly property string microphone: glyph(0xF036C)
  readonly property string microphoneOff: glyph(0xF036D)

  // brightness
  readonly property string brightnessLow: glyph(0xF00DE)
  readonly property string brightnessMedium: glyph(0xF00DF)
  readonly property string brightnessHigh: glyph(0xF00E0)

  // bluetooth
  readonly property string bluetoothOff: glyph(0xF00B2)
  readonly property string bluetoothOn: glyph(0xF00AF)
  readonly property string bluetoothConnected: glyph(0xF00B1)

  // battery: index 0..10 = 0%..100%
  readonly property var batteryLevels: [0xF008E, 0xF007A, 0xF007B, 0xF007C, 0xF007D, 0xF007E,
                                        0xF007F, 0xF0080, 0xF0081, 0xF0082, 0xF0079].map(glyph)
  readonly property var batteryChargingLevels: [0xF089F, 0xF089C, 0xF0086, 0xF0087, 0xF0088, 0xF089D,
                                                0xF0089, 0xF089E, 0xF008A, 0xF008B, 0xF0085].map(glyph)
  readonly property string batteryAlert: glyph(0xF0083)
  readonly property string batteryUnknown: glyph(0xF0091)
  readonly property string plug: glyph(0xF06A5)

  // session / power
  readonly property string power: glyph(0xF0425)
  readonly property string restart: glyph(0xF0709)
  readonly property string logout: glyph(0xF0343)
  readonly property string sleep: glyph(0xF04B2)
  readonly property string hibernate: glyph(0xF0717)

  // system
  readonly property string cpu: glyph(0xF0EE0)
  readonly property string memory: glyph(0xF035B)
  readonly property string thermometerLow: glyph(0xF10C3)
  readonly property string thermometer: glyph(0xF050F)
  readonly property string thermometerHigh: glyph(0xF10C2)

  // network: wifiLevels index 0..4 = no signal..full
  readonly property var wifiLevels: [0xF092F, 0xF091F, 0xF0922, 0xF0925, 0xF0928].map(glyph)
  readonly property string wifiOff: glyph(0xF092D)
  readonly property string wifiAlert: glyph(0xF092B)
  readonly property string ethernet: glyph(0xF0200)
  readonly property string disconnected: glyph(0xF0318)

  // device types
  readonly property string headphones: glyph(0xF02CB)
  readonly property string headset: glyph(0xF02CE)
  readonly property string speaker: glyph(0xF04C3)
  readonly property string mouse: glyph(0xF037D)
  readonly property string keyboard: glyph(0xF030C)
  readonly property string phone: glyph(0xF011C)
  readonly property string gamepad: glyph(0xF0296)
  readonly property string laptop: glyph(0xF0322)
  readonly property string monitor: glyph(0xF0379)
}
