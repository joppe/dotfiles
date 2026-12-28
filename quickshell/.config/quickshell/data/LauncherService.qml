pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// Installed apps (.desktop files): searching, ranking and launching. No UI in here.
// Launch counts are kept in ~/.local/state/quickshell/by-shell/<id>/launcher.json.
Scope {
  id: launcher

  // Apps with Terminal=true are run in this; their command is appended.
  readonly property var terminal: ["ghostty", "-e"]

  property string query: ""

  // Matching DesktopEntry objects, best match first. All apps when there is no query.
  readonly property var results: {
    const q = query.trim().toLowerCase()
    const hidden = Array.from(Config.hiddenApps, app => app.toLowerCase())
    return DesktopEntries.applications.values
      .filter(app => !app.noDisplay && ![app.id, app.name].some(n => hidden.includes(n.toLowerCase())))
      .map(app => ({ app: app, rank: rank(app, q), count: adapter.counts[app.id] ?? 0 }))
      .filter(r => r.rank >= 0)
      .sort((a, b) => a.rank - b.rank || b.count - a.count || a.app.name.localeCompare(b.app.name))
      .map(r => r.app)
  }

  // Lower is better, -1 = no match. Equal ranks are ordered by launch count.
  function rank(app, q) {
    if (q === "") return 0
    const name = app.name.toLowerCase()
    if (name.startsWith(q)) return 0
    if (name.split(/[\s\-_.]+/).some(word => word.startsWith(q))) return 1
    if (name.includes(q)) return 2
    const all = [name, app.genericName, ...app.keywords].join(" ").toLowerCase()
    return q.split(/\s+/).every(word => all.includes(word)) ? 3 : -1
  }

  function launch(app) {
    if (!app) return
    adapter.counts = Object.assign({}, adapter.counts, { [app.id]: (adapter.counts[app.id] ?? 0) + 1 })
    if (app.runInTerminal)
      Quickshell.execDetached({ command: [...terminal, ...app.command], workingDirectory: app.workingDirectory })
    else
      app.execute()
  }

  // Image source for an app's icon, "" if the icon theme has none.
  function iconFor(app) {
    if (app.icon.startsWith("/")) return "file://" + app.icon
    return app.icon ? Quickshell.iconPath(app.icon, true) : ""
  }

  FileView {
    path: Quickshell.statePath("launcher.json")
    printErrors: false
    blockLoading: true
    onAdapterUpdated: writeAdapter()

    JsonAdapter {
      id: adapter
      property var counts: ({}) // desktop entry id → times launched
    }
  }
}
