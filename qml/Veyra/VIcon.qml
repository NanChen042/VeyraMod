// Vector icon from IconData.js (Phosphor Icons 256x256 filled paths or legacy 24x24 strokes).
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import "IconData.js" as IconData

Item {
    id: icon
    property string name
    property color color: Theme.t1
    property real size: 16
    property real strokeWidth: 1.7
    // .play svg: fill:currentColor; stroke:none (the filled play/pause glyphs).
    property bool filled: false
    readonly property bool known: IconData.paths[name] !== undefined
    readonly property real viewBox: IconData.viewBox || 24
    readonly property bool useFill: (IconData.filledPaths === true) || filled
    readonly property bool softwareRendering: (typeof vySoftwareUi !== "undefined" && vySoftwareUi)
        || GraphicsInfo.api === GraphicsInfo.Software
    // Bumped when the interface's graphics device was lost and recreated (GPU reset): Qt
    // 6.8.3's curve renderer then leaves the new nodes empty until the path changes.
    readonly property int deviceGeneration: (typeof veyra !== "undefined" && veyra) ? (veyra.uiDeviceGeneration || 0) : 0

    implicitWidth: size
    implicitHeight: size

    function softwareSvg() {
        const paint = "rgb(" + Math.round(color.r * 255) + "," + Math.round(color.g * 255) + "," + Math.round(color.b * 255) + ")"
        const vb = icon.viewBox
        const svg = '<svg xmlns="http://www.w3.org/2000/svg" width="' + vb + '" height="' + vb + '" viewBox="0 0 ' + vb + ' ' + vb + '"'
            + ' fill="' + (icon.useFill ? paint : "none") + '" stroke="' + (icon.useFill ? "none" : paint)
            + '" opacity="' + color.a + '" stroke-width="' + (icon.useFill ? 0 : strokeWidth) + '" stroke-linecap="round" stroke-linejoin="round">'
            + '<path d="' + IconData.paths[name] + '"/></svg>'
        return "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
    }

    // Instantiate only ONE render node (Image for software UI, Shape for GPU UI)
    // to halve scene-graph node count across hundreds of icons.
    Loader {
        anchors.fill: parent
        active: icon.known
        sourceComponent: icon.softwareRendering ? swIconComp : gpuIconComp
    }
    Component {
        id: swIconComp
        Image {
            objectName: "software-icon-image"
            width: icon.size; height: icon.size
            source: icon.softwareSvg()
            sourceSize.width: Math.max(1, Math.ceil(icon.size * Screen.devicePixelRatio))
            sourceSize.height: Math.max(1, Math.ceil(icon.size * Screen.devicePixelRatio))
            cache: true
            smooth: true
        }
    }
    Component {
        id: gpuIconComp
        Shape {
            width: icon.viewBox
            height: icon.viewBox
            scale: icon.size / icon.viewBox
            transformOrigin: Item.TopLeft
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: icon.useFill ? icon.color : "transparent"
                strokeColor: icon.useFill ? "transparent" : icon.color
                strokeWidth: icon.useFill ? 0 : icon.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: icon.known ? IconData.paths[icon.name] + (icon.deviceGeneration % 2 ? " " : "") : "" }
            }
        }
    }
}
