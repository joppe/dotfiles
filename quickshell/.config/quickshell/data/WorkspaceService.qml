pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// niri workspaces, kept up to date through niri's event stream. No UI in here.
Scope {
  id: service

  // [{ id, idx, name, output, is_active, is_focused, is_urgent, active_window_id }]
  property var workspaces: []

  function forOutput(output) {
    return workspaces.filter(w => w.output === output).sort((a, b) => a.idx - b.idx)
  }

  // Indexes are per monitor, so focus the monitor first.
  function focus(workspace) {
    Quickshell.execDetached(["sh", "-c",
      'niri msg action focus-monitor "$1" && niri msg action focus-workspace "$2"',
      "sh", workspace.output, workspace.idx.toString()])
  }

  function handle(line) {
    let event
    try {
      event = JSON.parse(line)
    } catch (e) {
      console.warn("WorkspaceService: cannot parse niri event:", e)
      return
    }

    if (event.WorkspacesChanged) {
      workspaces = event.WorkspacesChanged.workspaces
    } else if (event.WorkspaceActivated) {
      const { id, focused } = event.WorkspaceActivated
      const output = workspaces.find(w => w.id === id)?.output
      workspaces = workspaces.map(w => Object.assign({}, w, {
        is_active: w.output === output ? w.id === id : w.is_active,
        is_focused: focused ? w.id === id : w.is_focused
      }))
    } else if (event.WorkspaceActiveWindowChanged) {
      const e = event.WorkspaceActiveWindowChanged
      update(e.workspace_id, { active_window_id: e.active_window_id })
    } else if (event.WorkspaceUrgencyChanged) {
      const e = event.WorkspaceUrgencyChanged
      update(e.id, { is_urgent: e.urgent })
    }
  }

  function update(id, changes) {
    workspaces = workspaces.map(w => w.id === id ? Object.assign({}, w, changes) : w)
  }

  // The stream starts with the full state, so a restart also resyncs.
  Process {
    id: events
    command: ["niri", "msg", "--json", "event-stream"]
    running: true
    stdout: SplitParser {
      onRead: line => service.handle(line)
    }
    onExited: restartTimer.start()
  }

  Timer {
    id: restartTimer
    interval: 2000
    onTriggered: events.running = true
  }
}
