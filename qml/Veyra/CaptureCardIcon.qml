// Bespoke theme-harmonized HDMI Capture Card duotone/glass illustration (zero outer box/border).
import QtQuick
import QtQuick.Shapes

Item {
    id: art
    property real size: 46
    property bool live: false
    property bool hovered: false
    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    readonly property color accentPrimary: Theme.accent
    // Harmonized secondary gradient stop tailored to each palette (warm sunset in Dusk).
    readonly property color accentSecondary: Theme.dusk
        ? (Theme.accentName === "orange" ? "#C084FC"
           : Theme.accentName === "rose" ? "#F48FB1"
           : Qt.darker(Theme.accent, 1.22))
        : Theme.light
        ? Qt.lighter(Theme.accent, 1.18)
        : Qt.darker(Theme.accent, 1.24)

    // Frosted card chassis surface adapts cleanly to Light, Dusk, and Classic palettes.
    readonly property color bodyTop: Theme.light
        ? Qt.rgba(1, 1, 1, 0.98)
        : Theme.dusk ? "#2A2447" : "#282A34"
    readonly property color bodyBot: Theme.light
        ? Qt.tint("#FFFFFF", Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.10))
        : Theme.dusk ? "#1B1732" : "#1C1D25"
    readonly property color bodyStroke: Theme.light
        ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, hovered ? 0.85 : 0.65)
        : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, hovered ? 0.90 : 0.68)
    readonly property color ledColor: live ? Theme.ok : Theme.accent

    Shape {
        id: vec
        width: 48
        height: 48
        anchors.centerIn: parent
        scale: Math.min(art.width, art.height) / 48
        antialiasing: true
        preferredRendererType: (typeof vySoftwareUi !== "undefined" && vySoftwareUi)
            ? Shape.GeometryRenderer : Shape.CurveRenderer

        // 1. Floating 16:9 video-stream card emerging behind top-right of the capture unit
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 15; y1: 6; x2: 43; y2: 28
                GradientStop { position: 0.0; color: art.accentPrimary }
                GradientStop { position: 1.0; color: art.accentSecondary }
            }
            PathSvg {
                path: "M 20 7 H 38 A 5 5 0 0 1 43 12 V 23 A 5 5 0 0 1 38 28 H 20 A 5 5 0 0 1 15 23 V 12 A 5 5 0 0 1 20 7 Z"
            }
        }

        // 2. Crisp viewfinder corner bracket inside the stream plane
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.dusk ? Qt.rgba(0.07, 0.07, 0.12, 0.65) : Qt.rgba(1, 1, 1, 0.88)
            strokeWidth: 1.7
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M 34.2 11.2 H 38.4 V 15.4"
            }
        }

        // 3. Soft subtle drop separation under the foreground capture unit
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: Theme.light
                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                : Qt.rgba(0, 0, 0, 0.30)
            PathSvg {
                path: "M 11 18 H 31 A 6 6 0 0 1 37 24 V 36 A 6 6 0 0 1 31 42 H 11 A 6 6 0 0 1 5 36 V 24 A 6 6 0 0 1 11 18 Z"
            }
        }

        // 4. Foreground frosted-glass HDMI capture card chassis
        ShapePath {
            strokeWidth: 1.4
            strokeColor: art.bodyStroke
            fillGradient: LinearGradient {
                x1: 21; y1: 16; x2: 21; y2: 40
                GradientStop { position: 0.0; color: art.bodyTop }
                GradientStop { position: 1.0; color: art.bodyBot }
            }
            PathSvg {
                path: "M 11 16 H 31 A 6 6 0 0 1 37 22 V 34 A 6 6 0 0 1 31 40 H 11 A 6 6 0 0 1 5 34 V 22 A 6 6 0 0 1 11 16 Z"
            }
        }

        // 5. Left optical capture ring (duotone accent ring + glowing inner dot)
        ShapePath {
            fillColor: Qt.rgba(art.accentPrimary.r, art.accentPrimary.g, art.accentPrimary.b, Theme.light ? 0.12 : 0.16)
            strokeColor: art.accentPrimary
            strokeWidth: 1.6
            PathSvg {
                path: "M 14.5 23.2 A 4.8 4.8 0 1 1 14.49 23.2 Z"
            }
        }
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: art.accentPrimary
            PathSvg {
                path: "M 14.5 26.2 A 1.8 1.8 0 1 1 14.49 26.2 Z"
            }
        }

        // 6. Right iconic chamfered HDMI port silhouette
        ShapePath {
            fillColor: Qt.rgba(art.accentPrimary.r, art.accentPrimary.g, art.accentPrimary.b, Theme.light ? 0.14 : 0.20)
            strokeColor: art.accentPrimary
            strokeWidth: 1.3
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M 24.0 23.6 H 31.4 C 31.9 23.6 32.3 24.0 32.3 24.5 V 26.3 L 31.1 27.6 H 24.3 L 23.1 26.3 V 24.5 C 23.1 24.0 23.5 23.6 24.0 23.6 Z"
            }
        }

        // 7. Hardware live status light bar below HDMI port
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: art.ledColor
            PathSvg {
                path: "M 24.4 31.3 H 31.0 A 1.2 1.2 0 0 1 31.0 33.7 H 24.4 A 1.2 1.2 0 0 1 24.4 31.3 Z"
            }
        }
    }
}
