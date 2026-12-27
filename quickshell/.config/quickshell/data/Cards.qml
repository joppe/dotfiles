pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Sound cards and their profiles (pulsemixer's "Cards" view).
// Quickshell's PipeWire service doesn't expose devices, so this goes through pactl.
Scope {
  id: cards

  // [{ name, description, activeProfile, profiles: [{ name, description, available, sinks, sources }] }]
  property var cards: []

  function setProfile(cardName, profileName) {
    Quickshell.execDetached(["pactl", "set-card-profile", cardName, profileName])
  }

  function profileDescription(card, profileName) {
    const p = card.profiles.find(p => p.name === profileName)
    return p ? p.description : profileName
  }

  function refresh() {
    lister.running = true
  }

  function parse(json) {
    try {
      return JSON.parse(json).map(c => ({
        name: c.name,
        description: (c.properties && c.properties["device.description"]) || c.name,
        activeProfile: c.active_profile,
        profiles: Object.entries(c.profiles)
          .map(([name, p]) => ({
            name: name,
            description: p.description,
            available: p.available,
            sinks: p.sinks,
            sources: p.sources,
            priority: p.priority
          }))
          .sort((a, b) => b.priority - a.priority)
      }))
    } catch (e) {
      console.warn("Cards: failed to parse pactl output:", e)
      return cards.cards
    }
  }

  Process {
    id: lister
    command: ["pactl", "-f", "json", "list", "cards"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: cards.cards = cards.parse(text)
    }
  }

  // Refresh whenever a card is added, removed or changes profile.
  Process {
    id: watcher
    command: ["pactl", "subscribe"]
    running: true
    stdout: SplitParser {
      onRead: line => { if (line.includes(" on card ")) debounce.restart() }
    }
    onExited: restartTimer.start()
  }

  Timer {
    id: debounce
    interval: 150
    onTriggered: cards.refresh()
  }

  Timer {
    id: restartTimer
    interval: 2000
    onTriggered: { watcher.running = true; cards.refresh() }
  }
}
