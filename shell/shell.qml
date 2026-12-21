import Quickshell
import Quickshell.Wayland
import QtQuick
import Neticus.Generated
import qs.frame

ShellRoot {
  Variants {
    model: Quickshell.screens

    Scope {
      id: scope
      required property ShellScreen modelData

      // The frame widens into the bar on the screens the machine says have one.
      readonly property int leftInset: Config.barOutputs.indexOf(modelData.name) >= 0
        ? Tokens.frameBar
        : Tokens.frameThickness

      PanelWindow {
        id: win
        screen: scope.modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "neticus-frame"

        anchors { top: true; bottom: true; left: true; right: true }

        // Whole window minus the hole = only the frame takes input
        mask: Region {
          x: frame.holeX
          y: frame.holeY
          width: frame.holeWidth
          height: frame.holeHeight
          intersection: Intersection.Xor
        }

        DesktopFrame {
          id: frame
          anchors.fill: parent
          borderThickness: Tokens.frameThickness
          leftInset: scope.leftInset
          chamfer: Tokens.frameChamfer
          color: Tokens.black
        }
      }

      // Windows must not tile under the frame: four 1px panels reserve its width.
      component ExclusionZone: PanelWindow {
        screen: scope.modelData
        mask: Region {}
        implicitWidth: 1
        implicitHeight: 1
        exclusiveZone: Tokens.frameThickness
      }

      ExclusionZone { anchors.left: true; exclusiveZone: scope.leftInset }
      ExclusionZone { anchors.top: true }
      ExclusionZone { anchors.right: true }
      ExclusionZone { anchors.bottom: true }
    }
  }
}
