// Bespoke standalone HDMI Capture Card hardware illustration (pure vector, zero box/border).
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

    readonly property color bodyTop: Theme.light ? "#323848" : Theme.dusk ? "#3E3A62" : "#363844"
    readonly property color bodyBot: Theme.light ? "#171A23" : Theme.dusk ? "#1F1C36" : "#1B1C24"
    readonly property color accentTint: Theme.accent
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

        // 1. Back luminous video-stream card emerging behind hardware chassis
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 14; y1: 5; x2: 44; y2: 28
                GradientStop { position: 0.0; color: Qt.rgba(art.accentTint.r, art.accentTint.g, art.accentTint.b, art.hovered ? 1.0 : 0.92) }
                GradientStop { position: 1.0; color: Qt.rgba(art.accentTint.r, art.accentTint.g, art.accentTint.b, Theme.light ? 0.55 : 0.48) }
            }
            PathSvg {
                path: "M 20 6 H 38 A 6 6 0 0 1 44 12 V 22 A 6 6 0 0 1 38 28 H 20 A 6 6 0 0 1 14 22 V 12 A 6 6 0 0 1 20 6 Z"
            }
        }

        // 2. Broadcast viewfinder bracket in top-right of the video stream plane
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(1, 1, 1, Theme.dusk ? 0.82 : 0.90)
            strokeWidth: 1.6
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M 34.5 10.2 H 38.8 V 14.5"
            }
        }

        // 3. Soft contact shadow under chassis (light & dark depth separation)
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: Qt.rgba(0, 0, 0, Theme.light ? 0.16 : 0.34)
            PathSvg {
                path: "M 11 17 H 32 A 7 7 0 0 1 39 24 V 36 A 7 7 0 0 1 32 43 H 11 A 7 7 0 0 1 4 36 V 24 A 7 7 0 0 1 11 17 Z"
            }
        }

        // 4. Precision anodized HDMI capture box main chassis
        ShapePath {
            strokeWidth: 1
            strokeColor: Qt.rgba(1, 1, 1, Theme.light ? 0.16 : 0.24)
            fillGradient: LinearGradient {
                x1: 21; y1: 15; x2: 21; y2: 41
                GradientStop { position: 0.0; color: art.bodyTop }
                GradientStop { position: 1.0; color: art.bodyBot }
            }
            PathSvg {
                path: "M 11 15 H 32 A 7 7 0 0 1 39 22 V 34 A 7 7 0 0 1 32 41 H 11 A 7 7 0 0 1 4 34 V 22 A 7 7 0 0 1 11 15 Z"
            }
        }

        // 5. Machined top-edge bevel sheen
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(1, 1, 1, Theme.light ? 0.28 : 0.32)
            strokeWidth: 1
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: "M 11 16.5 H 32"
            }
        }

        // 6. Optical signal ring recessed housing (left faceplate)
        ShapePath {
            fillColor: "#0E1018"
            strokeColor: Qt.rgba(1, 1, 1, 0.22)
            strokeWidth: 1.1
            PathSvg {
                path: "M 15.5 21.8 A 6.2 6.2 0 1 1 15.49 21.8 Z"
            }
        }

        // 7. Optical capture accent ring
        ShapePath {
            fillColor: Qt.rgba(art.accentTint.r, art.accentTint.g, art.accentTint.b, 0.24)
            strokeColor: art.accentTint
            strokeWidth: 1.7
            PathSvg {
                path: "M 15.5 24.8 A 3.2 3.2 0 1 1 15.49 24.8 Z"
            }
        }

        // 8. Lens specular glint
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: Qt.rgba(1, 1, 1, 0.88)
            PathSvg {
                path: "M 14.2 25.8 A 1.0 1.0 0 1 1 14.19 25.8 Z"
            }
        }

        // 9. Iconic chamfered HDMI port receptacle (right faceplate)
        ShapePath {
            fillColor: "#0B0D14"
            strokeColor: Qt.rgba(1, 1, 1, 0.24)
            strokeWidth: 0.9
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M 25.4 23.0 H 34.0 C 34.55 23.0 35.0 23.45 35.0 24.0 V 26.0 L 33.6 27.6 H 25.8 L 24.4 26.0 V 24.0 C 24.4 23.45 24.85 23.0 25.4 23.0 Z"
            }
        }

        // 10. HDMI internal contact tongue
        ShapePath {
            fillColor: "transparent"
            strokeColor: art.accentTint
            strokeWidth: 1.3
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: "M 26.4 25.2 H 33.0"
            }
        }

        // 11. Hardware signal LED light bar
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: art.ledColor
            PathSvg {
                path: "M 26.2 31.4 H 33.2 A 1.2 1.2 0 0 1 33.2 33.8 H 26.2 A 1.2 1.2 0 0 1 26.2 31.4 Z"
            }
        }
    }
}
