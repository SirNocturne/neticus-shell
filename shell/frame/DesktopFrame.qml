import QtQuick
import QtQuick.Shapes

Item {
  id: root

  // Customizable properties
  property int borderThickness: 10
  property int leftInset: 50        // bar width: the left border is is thicker
  property int chamfer: 15          // size of the 45 degree corner cuts
  property color color: "#1e1e2e"

  // Geometry of the inner opening, so other code can use it
  readonly property real holeX: leftInset
  readonly property real holeY: borderThickness
  readonly property real holeWidth: width - leftInset - borderThickness
  readonly property real holeHeight: height - borderThickness * 2
  
  // Keep the cuts from overlapping on small screens
  readonly property real c: Math.min(chamfer, holeWidth / 2, holeHeight / 2)

  readonly property real x0: holeX
  readonly property real y0: holeY
  readonly property real x1: holeX + holeWidth
  readonly property real y1: holeY + holeHeight
  
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer  // smooth diagonals (Qt 6.6+)

    ShapePath {
      fillRule: ShapePath.OddEvenFill
      fillColor: root.color
      strokeColor: "transparent"
      strokeWidth: -1

      // Outer rectangle (the whole screen)
      startX: 0; startY: 0
      PathLine { x: root.width; y: 0 }
      PathLine { x: root.width; y: root.height }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }

      // Inner octagon (the hole)
      PathMove { x: root.x0 + root.c; y: root.y0 }
      PathLine { x: root.x1 - root.c; y: root.y0 }
      PathLine { x: root.x1; y: root.y0 + root.c }
      PathLine { x: root.x1; y: root.y1 - root.c }
      PathLine { x: root.x1 - root.c; y: root.y1 }
      PathLine { x: root.x0 + root.c; y: root.y1 }
      PathLine { x: root.x0; y: root.y1 - root.c }
      PathLine { x: root.x0; y: root.y0 + root.c }
      PathLine { x: root.x0 + root.c; y: root.y0 }
    }
  }
}
