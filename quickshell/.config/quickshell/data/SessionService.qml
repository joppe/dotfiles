pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../settings"

// Lock / suspend / hibernate / log out / restart / shut down. No UI in here.
// Availability comes from logind (CanSuspend, CanHibernate, ...).
Scope {
  id: session

  property var can: ({ suspend: true, hibernate: true, reboot: true, poweroff: true })

  readonly property var actions: [
    { id: "lock",      label: "Lock",      icon: Icons.lock,      confirm: false, available: true },
    { id: "suspend",   label: "Suspend",   icon: Icons.sleep,     confirm: false, available: can.suspend },
    { id: "hibernate", label: "Hibernate", icon: Icons.hibernate, confirm: false, available: can.hibernate },
    { id: "logout",    label: "Log out",   icon: Icons.logout,    confirm: true,  available: true },
    { id: "reboot",    label: "Restart",   icon: Icons.restart,   confirm: true,  available: can.reboot },
    { id: "poweroff",  label: "Shut down", icon: Icons.power,     confirm: true,  available: can.poweroff }
  ]

  // Suspend and hibernate lock first, like the Mod+Shift+Escape keybind in niri.
  readonly property var commands: ({
    lock:      ["swaylock", "-f"],
    suspend:   ["sh", "-c", "swaylock -f && systemctl suspend"],
    hibernate: ["sh", "-c", "swaylock -f && systemctl hibernate"],
    logout:    ["niri", "msg", "action", "quit", "--skip-confirmation"],
    reboot:    ["systemctl", "reboot"],
    poweroff:  ["systemctl", "poweroff"]
  })

  function run(id) {
    const cmd = commands[id]
    if (cmd) Quickshell.execDetached(cmd)
  }

  // Ask logind what is allowed on this machine.
  Process {
    running: true
    command: ["sh", "-c", `
      for m in CanSuspend CanHibernate CanReboot CanPowerOff; do
        printf '%s=' "$m"
        busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager "$m" | cut -d'"' -f2
      done`]
    stdout: StdioCollector {
      onStreamFinished: {
        const r = {}
        for (const line of text.trim().split("\n")) {
          const [k, v] = line.split("=")
          r[k] = v === "yes" || v === "challenge"
        }
        session.can = {
          suspend: r.CanSuspend ?? true,
          hibernate: r.CanHibernate ?? true,
          reboot: r.CanReboot ?? true,
          poweroff: r.CanPowerOff ?? true
        }
      }
    }
  }
}
