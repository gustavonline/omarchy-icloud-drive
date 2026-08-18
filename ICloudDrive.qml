import QtQuick
import Quickshell
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.gustavonline.icloud-drive"

  readonly property string toggleCommand: decodeURIComponent(
    String(Qt.resolvedUrl("toggle-icloud-drive")).replace(/^file:\/\//, "")
  )

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    tooltipText: "iCloud Drive"

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) {
        Quickshell.execDetached([root.toggleCommand])
      }
    }
  }
}
