pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick
import "../settings"

// Notification daemon: popups, history and do not disturb. No UI in here.
// The history is the list of notifications not yet cleared; it survives a reload, not a restart.
Singleton { // not Scope: PersistentProperties only survives a reload in a Singleton
  id: service

  property int popupSeconds: 5     // apps may ask for longer, up to maxPopupSeconds
  property int maxPopupSeconds: 30
  property int maxPopups: 5
  property int maxHistory: 50

  readonly property bool doNotDisturb: UserSettings.doNotDisturb
  readonly property var history: server.trackedNotifications.values.slice().reverse() // newest first
  readonly property var popups: history.filter(n => popupIds.includes(n.id)).slice(0, maxPopups)
  readonly property bool hasUnread: history.some(n => unreadIds.includes(n.id))

  property var popupIds: []
  property var unreadIds: []

  // A new notification, or an existing one with new content.
  signal announced(var notification)

  function announce(n) {
    setTime(n.id, Date.now())
    if (!unreadIds.includes(n.id) && Dialogs.active !== "notifications") unreadIds = unreadIds.concat([n.id])
    if ((!doNotDisturb || isCritical(n)) && !popupIds.includes(n.id)) popupIds = popupIds.concat([n.id])
    announced(n)
  }

  // The popup timed out: keep it in the history, unless the app asked not to.
  function expirePopup(n) {
    popupIds = popupIds.filter(id => id !== n.id)
    if (n.transient) n.expire()
  }

  // The user closed the popup, so it has been seen.
  function closePopup(n) {
    unreadIds = unreadIds.filter(id => id !== n.id)
    expirePopup(n)
  }

  function activate(n) {
    const action = n.actions.find(a => a.identifier === "default")
    closePopup(n)
    if (action) action.invoke()
  }

  // The history is open: everything has been seen, popups are no longer needed.
  function markRead() {
    unreadIds = []
    popupIds = []
  }
  function remove(n) { n.dismiss() }
  function clear() { for (const n of history) n.dismiss() }
  function toggleDoNotDisturb() { UserSettings.doNotDisturb = !UserSettings.doNotDisturb }

  // --- helpers ---
  function isCritical(n) { return n.urgency === NotificationUrgency.Critical }

  // Buttons to show; "default" is what clicking the notification does.
  function buttons(n) { return n.actions.filter(a => a.identifier !== "default" && a.text !== "") }

  // Image source, or "" when there is nothing usable.
  function iconSource(n) {
    if (n.image) return n.image
    for (const icon of [n.appIcon, n.desktopEntry]) {
      if (!icon) continue
      if (icon.startsWith("file://")) return icon
      if (icon.startsWith("/")) return "file://" + icon
      const path = Quickshell.iconPath(icon, true)
      if (path) return path
    }
    return ""
  }

  function popupMs(n) {
    return Math.max(popupSeconds * 1000, Math.min(maxPopupSeconds * 1000, n.expireTimeout)) // already in ms
  }

  function timeText(n) {
    const ms = JSON.parse(state.times)[n.id]
    if (!ms) return ""
    const date = new Date(ms)
    const today = date.toDateString() === TimeService.date.toDateString()
    return Qt.formatDateTime(date, today ? "HH:mm" : "d MMM HH:mm")
  }

  // Arrival times, by id; only for notifications that still exist.
  function setTime(id, ms) {
    const old = JSON.parse(state.times)
    const times = {}
    for (const n of server.trackedNotifications.values)
      if (old[n.id]) times[n.id] = old[n.id]
    times[id] = ms
    state.times = JSON.stringify(times)
  }

  PersistentProperties {
    id: state
    reloadableId: "notifications"
    property string times: "{}"
  }

  NotificationServer {
    id: server
    keepOnReload: true
    persistenceSupported: true
    actionsSupported: true
    imageSupported: true
    bodyMarkupSupported: false // bodies are shown as plain text

    onNotification: n => {
      n.tracked = true
      if (n.lastGeneration) return // still there after a reload
      service.announce(n)
      for (const old of service.history.slice(service.maxHistory)) old.expire()
    }
  }

  // Apps can replace the content of a notification; show it again when they do.
  Instantiator {
    model: server.trackedNotifications
    delegate: Connections {
      required property var modelData
      target: modelData
      function onSummaryChanged() { service.announce(modelData) }
      function onBodyChanged() { service.announce(modelData) }
    }
  }

  Connections {
    target: Dialogs
    function onActiveChanged() { if (Dialogs.active === "notifications") service.markRead() }
  }

  // `qs ipc call notifications toggleDnd` / `... notifications clear`, e.g. for keybinds.
  IpcHandler {
    target: "notifications"
    function toggleDnd(): void { service.toggleDoNotDisturb() }
    function clear(): void { service.clear() }
  }
}
