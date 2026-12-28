pragma Singleton

import Quickshell
import Quickshell.Services.Polkit
import QtQuick

// Polkit agent: apps that need admin rights ask for the password through this. No UI in here.
Scope {
  id: polkit

  readonly property bool active: agent.isActive
  readonly property bool registered: agent.isRegistered
  readonly property var flow: agent.flow

  readonly property string message: flow?.message ?? ""
  readonly property string actionId: flow?.actionId ?? ""
  readonly property string user: flow?.selectedIdentity?.displayName ?? ""
  readonly property bool canRespond: flow?.isResponseRequired ?? false
  readonly property bool responseVisible: flow?.responseVisible ?? false
  readonly property string prompt: (flow?.inputPrompt ?? "").replace(/:\s*$/, "")

  // Extra information from the login system, e.g. about a fingerprint reader.
  readonly property bool isError: (flow?.failed ?? false) || (flow?.supplementaryIsError ?? false)
  readonly property string status: flow?.supplementaryMessage ? flow.supplementaryMessage
                                 : flow?.failed ? "That didn't work, try again"
                                 : ""

  function submit(text) { if (canRespond) flow.submit(text) }
  function cancel() { flow?.cancelAuthenticationRequest() }

  PolkitAgent { id: agent }
}
