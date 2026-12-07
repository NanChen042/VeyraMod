// Standardized GPU-antialiased loading spinner (Shape.CurveRenderer).
// Replaces legacy CPU Canvas ring for razor-sharp rendering at any DPI.
import QtQuick
import QtQuick.Shapes

Item {
    id: spin
    // Standard presets: sm = 14, md = 18, lg = 24
    property int size: 14
    property color color: Theme.accent
    property real strokeWidth: Math.max(1.8, size * 0.13)
    readonly property int devGen: (typeof veyra !== "undefined" && veyra) ? (veyra.uiDeviceGeneration || 0) : 0

    implicitWidth: size
    implicitHeight: size

    Shape {
        id: track
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.tint(Theme.light ? 0.12 : 0.16)
            strokeWidth: spin.strokeWidth
            PathAngleArc {
                centerX: spin.width / 2
                centerY: spin.height / 2
                radiusX: Math.max(1, spin.width / 2 - spin.strokeWidth)
                radiusY: Math.max(1, spin.height / 2 - spin.strokeWidth)
                startAngle: 0
                sweepAngle: 360
            }
        }
    }

    Shape {
        id: arc
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: spin.color
            strokeWidth: spin.strokeWidth
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: spin.width / 2
                centerY: spin.height / 2
                radiusX: Math.max(1, spin.width / 2 - spin.strokeWidth)
                radiusY: Math.max(1, spin.height / 2 - spin.strokeWidth)
                startAngle: -90 + (spin.devGen % 2 ? 0.01 : 0)
                sweepAngle: 105
            }
        }
        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: 780
            loops: Animation.Infinite
            running: spin.visible && !Theme.reduced
        }
    }
}
