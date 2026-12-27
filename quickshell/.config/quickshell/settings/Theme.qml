pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel

// Active theme + discovery of available themes.
// Every themes/*.qml file is a theme, except files starting with "_" (e.g. _BaseTheme.qml).
// The selected theme's file name (without .qml) is saved in UserSettings.theme.
Scope {
  id: theme

  readonly property string fallback: "CatppuccinMocha"
  readonly property string current: UserSettings.theme

  // The colours everything binds to: Theme.colors.<role>
  readonly property QtObject colors: load(current) ?? load(fallback)

  // [{ id, name, colors }] for the picker
  property var themes: []

  function select(id) {
    if (load(id)) UserSettings.theme = id
  }

  property var cache: ({})
  function load(id) {
    if (!id) return null
    if (cache[id]) return cache[id]
    const component = Qt.createComponent(Qt.resolvedUrl("../themes/" + id + ".qml"))
    if (component.status !== Component.Ready) {
      console.warn("Theme: cannot load", id, component.errorString())
      return null
    }
    const obj = component.createObject(theme)
    cache[id] = obj
    return obj
  }

  function prettify(id) {
    return id.replace(/([a-z0-9])([A-Z])/g, "$1 $2")
  }

  function rebuild() {
    const list = []
    for (let i = 0; i < folder.count; i++) {
      const file = folder.get(i, "fileName")
      if (file.startsWith("_")) continue
      const id = file.replace(/\.qml$/, "")
      const obj = load(id)
      if (obj) list.push({ id: id, name: obj.name || prettify(id), colors: obj })
    }
    themes = list
  }

  FolderListModel {
    id: folder
    folder: Qt.resolvedUrl("../themes")
    nameFilters: ["*.qml"]
    showDirs: false
    sortField: FolderListModel.Name
    onStatusChanged: if (status === FolderListModel.Ready) theme.rebuild()
    onCountChanged: if (status === FolderListModel.Ready) theme.rebuild()
  }

  // `qs -p <dir> ipc call theme set CatppuccinLatte` / `... theme list`
  IpcHandler {
    target: "theme"
    function set(id: string): void { theme.select(id) }
    function list(): string { return theme.themes.map(t => t.id).join("\n") }
  }
}
