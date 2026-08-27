import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.gustavonline.icloud-drive"

  readonly property string toggleCommand: decodeURIComponent(
    String(Qt.resolvedUrl("toggle-icloud-drive")).replace(/^file:\/\//, "")
  )
  readonly property int windowWidth: Math.max(320, Math.min(3840, Number(
    settings && settings.windowWidth ? settings.windowWidth : 920
  )))
  readonly property int windowHeight: Math.max(240, Math.min(2160, Number(
    settings && settings.windowHeight ? settings.windowHeight : 650
  )))

  property bool appOpen: false
  property bool busy: false
  property string feedback: ""
  property bool feedbackIsError: false

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function clearFeedback() {
    feedbackClearTimer.stop()
    feedback = ""
    feedbackIsError = false
  }

  function showTransientFeedback(message) {
    feedbackIsError = false
    feedback = message
    feedbackClearTimer.restart()
  }

  function showError(message) {
    feedbackClearTimer.stop()
    feedback = message
    feedbackIsError = true
  }

  function refreshStatus() {
    if (!statusProcess.running) statusProcess.running = true
  }

  function toggleApp() {
    if (toggleProcess.running) return
    busy = true
    clearFeedback()
    toggleProcess.command = [toggleCommand, "toggle", String(windowWidth), String(windowHeight)]
    toggleProcess.running = true
  }

  Component.onCompleted: refreshStatus()

  Timer {
    interval: 5000
    repeat: true
    running: true
    onTriggered: root.refreshStatus()
  }

  Timer {
    id: feedbackClearTimer
    interval: 3500
    repeat: false
    onTriggered: {
      root.feedback = ""
      root.feedbackIsError = false
    }
  }

  Process {
    id: statusProcess
    command: [root.toggleCommand, "status"]
    stdout: StdioCollector { id: statusOutput; waitForEnd: true }
    stderr: StdioCollector { id: statusError; waitForEnd: true }
    onExited: function(exitCode) {
      if (exitCode === 0) root.appOpen = String(statusOutput.text || "").trim() === "open"
      else {
        var details = String(statusError.text || "Could not read iCloud Drive status").trim()
        root.showError(details.length > 180 ? details.slice(0, 177) + "…" : details)
      }
    }
  }

  Process {
    id: toggleProcess
    running: false
    stdout: StdioCollector { id: toggleOutput; waitForEnd: true }
    stderr: StdioCollector { id: toggleError; waitForEnd: true }
    onExited: function(exitCode) {
      root.busy = false
      if (exitCode === 0) {
        var result = String(toggleOutput.text || "").trim()
        root.appOpen = result === "opened"
        root.showTransientFeedback(root.appOpen ? "iCloud Drive opened" : "iCloud Drive closed")
      } else {
        var details = String(toggleError.text || "Could not toggle iCloud Drive").trim()
        root.showError(details.length > 180 ? details.slice(0, 177) + "…" : details)
      }
      root.refreshStatus()
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    tooltipText: root.busy ? "Opening iCloud Drive…" : (root.feedback !== "" ? root.feedback : "iCloud Drive")
    active: root.appOpen
    enabled: !root.busy

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) root.toggleApp()
    }
  }
}
