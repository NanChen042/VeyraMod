// Design tokens, transcribed from the approved prototype's app.css.
//
// Three palettes under 设置 → 外观 → 界面配色:
//   * "classic" (default): the approved black-grey design, values preserved verbatim;
//   * "light":   a calm, low-glare studio alabaster/paper theme with deep slate ink
//                and dedicated dithered backdrop (make-backdrop-light.py) + graphite
//                pixel gamepad logo (make-logo-light.py);
//   * "dusk":    deep indigo-violet twilight with the peach -> pink sunset gradient
//                (VAccentFill.qml) and twilight backdrop (make-backdrop-dusk.py).
pragma Singleton
import QtQuick
import QtCore

QtObject {
    id: themeRoot

    // Persistent QML-side store so new VeyraMod UI preferences (6 accents, meters state,
    // and last window screen position) work immediately and persist across restarts.
    property Settings modStore: Settings {
        category: "VeyraModUi"
        property alias accentName: themeRoot.accentName
        property bool proMetersExpanded: false
        property bool hasWindowPos: false
        property int windowX: 0
        property int windowY: 0
    }

    function setAccent(id) {
        accentName = id
        if (typeof veyra !== "undefined" && veyra && veyra.setPreference)
            veyra.setPreference("accent", id)
    }
    // --- palette ------------------------------------------------------------
    // VeyraMod defaults to Dusk twilight ("dusk") with selectable accent themes.
    property string paletteName: "dusk"
    readonly property bool light: paletteName === "light"
    readonly property bool dusk: paletteName === "dusk"
    readonly property bool classic: !light && !dusk
    readonly property bool dark: !light

    // --- surfaces (GTA VI midnight-indigo in Dusk; crisp enterprise alabaster/white in Light) --
    readonly property color card: light ? "#F3F5F8" : dusk ? "#171528" : "#131317"
    readonly property color card2: light ? "#FFFFFF" : dusk ? "#1D1B31" : "#19191E"
    readonly property color card3: light ? "#EBEEF3" : dusk ? "#26243D" : "#24242A"
    readonly property color popover: light ? "#FFFFFF" : dusk ? "#22203A" : "#1B1B20"
    readonly property color dialog: light ? "#FFFFFF" : dusk ? "#18162B" : "#141418"
    readonly property color stroke: light ? Qt.rgba(0.059, 0.090, 0.165, 0.065)
                                  : dusk ? Qt.rgba(0.72, 0.70, 0.96, 0.055) : Qt.rgba(1, 1, 1, 0.04)
    readonly property color stroke2: light ? Qt.rgba(0.059, 0.090, 0.165, 0.12)
                                   : dusk ? Qt.rgba(0.72, 0.70, 0.96, 0.11) : Qt.rgba(1, 1, 1, 0.09)
    // Calm studio alabaster canvas in light mode so borderless white cards float cleanly.
    readonly property color bgOuter: light ? "#EFF2F6" : dusk ? "#11111E" : "#070709"
    readonly property color bgMid: light ? "#F4F6F9" : dusk ? "#151326" : "#0C0C10"
    readonly property color bgInner: light ? "#FFFFFF" : dusk ? "#1E1B33" : "#17171C"
    readonly property color videoBlack: "#000000"

    // Ink-tinted translucent overlay: replaces raw Qt.rgba(1,1,1,a) across controls
    // so hovers, tracks, dividers and selection rings stay crisp in light mode too.
    function tint(a) {
        return light ? Qt.rgba(0.059, 0.090, 0.165, a)
             : dusk  ? Qt.rgba(0.92, 0.88, 1.0, a)
                     : Qt.rgba(1, 1, 1, a)
    }

    // Neutral surfaces some components spell out (the node canvas, pills, overlays):
    // exact classic colour in classic, indigo-violet tinted in dusk, inverted to
    // calm cool-paper neutrals in light.
    function shade(r, g, b, a) {
        const alpha = a === undefined ? 1 : a
        if (light) {
            const avg = (r + g + b) / 3
            const v = Math.max(216, Math.min(252, Math.round(252 - avg * 0.55)))
            return Qt.rgba(Math.max(0, v - 3) / 255, Math.max(0, v - 1) / 255, Math.min(255, v + 2) / 255, alpha)
        }
        return dusk ? Qt.rgba(Math.min(255, r + 2) / 255, Math.max(0, g - 1) / 255, Math.min(255, b + 14) / 255, alpha)
                    : Qt.rgba(r / 255, g / 255, b / 255, alpha)
    }

    // --- top dock & floating playback bar tokens ----------------------------
    readonly property color dockBg: light ? "#FFFFFF" : shade(0, 0, 0)
    readonly property color dockBorder: light ? Qt.rgba(0.059, 0.090, 0.165, 0.08) : Qt.rgba(1, 1, 1, 0.09)
    readonly property color dockInd: light ? "#ECEFF4" : shade(38, 38, 45)
    readonly property color dockHover: light ? Qt.rgba(0.059, 0.090, 0.165, 0.06) : shade(26, 26, 31)
    readonly property color dockFg: light ? "#14171F" : "#FFFFFF"

    // Bar borders are pre-blended to high opacity against barBg because QML
    // Rectangle draws its border directly over the transparent window surface
    // rather than compositing over its fill (low-alpha dark borders produce a
    // dark halo around the outer perimeter).
    readonly property color barBg: light ? Qt.rgba(0.969, 0.976, 0.988, 0.96)
                                 : dusk ? Qt.rgba(0.094, 0.082, 0.157, 0.92)
                                        : Qt.rgba(0.082, 0.084, 0.102, 0.92)
    readonly property color barBorder: light ? Qt.rgba(0.835, 0.863, 0.906, 0.96)
                                     : dusk ? Qt.rgba(0.28, 0.25, 0.36, 0.94)
                                            : Qt.rgba(0.22, 0.23, 0.27, 0.94)
    readonly property color barPlayBg: light ? "#161922" : "#FFFFFF"
    readonly property color barPlayFg: light ? "#FFFFFF" : "#0A0A0C"
    readonly property color seekFill: light ? accent : "#FFFFFF"
    readonly property color seekThumb: "#FFFFFF"
    readonly property color seekThumbBorder: light ? accent : "transparent"

    // --- text (high-contrast crisp ink in light mode, clean lavender-white in dusk) ---
    readonly property color t1: light ? "#111827" : dusk ? "#F6F5FB" : "#F3F3F5"
    readonly property color t2: light ? "#4B5563"
                              : dusk ? "#B8B2D8" : Qt.rgba(0.953, 0.953, 0.961, 0.68)
    readonly property color t3: light ? "#6B7280"
                              : dusk ? "#857FA8" : Qt.rgba(0.953, 0.953, 0.961, 0.52)

    // --- accent and state -------------------------------------------------
    // Six curated theme accents calibrated for Dusk (GTA VI pastel), Light Studio, and dark modes.
    property string accentName: "orange"
    readonly property var accentSwatches: [
        { id: "orange",  lightHex: "#EA580C", darkHex: "#FF8A3D", duskHex: "#FFB0C8", label: dusk ? qsTr("Vice 柔粉") : qsTr("活力橙") },
        { id: "blue",    lightHex: "#2563EB", darkHex: "#3B82F6", duskHex: "#7CC4FA", label: qsTr("晴空蓝") },
        { id: "indigo",  lightHex: "#5E6AD2", darkHex: "#818CF8", duskHex: "#B8B2F5", label: qsTr("靛青紫") },
        { id: "emerald", lightHex: "#059669", darkHex: "#10B981", duskHex: "#5ED4B2", label: qsTr("薄荷青") },
        { id: "rose",    lightHex: "#E11D48", darkHex: "#FB7185", duskHex: "#FFE099", label: dusk ? qsTr("落日奶黄") : qsTr("珊瑚红") },
        { id: "white",   lightHex: "#18181B", darkHex: "#F3F3F5", duskHex: "#FFFFFF", label: light ? qsTr("石墨黑") : qsTr("纯白高反差") }
    ]
    readonly property var activeAccentSpec: {
        for (let i = 0; i < accentSwatches.length; ++i)
            if (accentSwatches[i].id === accentName) return accentSwatches[i]
        return accentSwatches[0]
    }
    readonly property bool accentWhite: accentName === "white"
    readonly property color accent: light ? activeAccentSpec.lightHex
                                  : dusk  ? activeAccentSpec.duskHex
                                          : activeAccentSpec.darkHex
    // Pastel accents in Dusk pair with GTA VI #11111E ink for crisp readability.
    readonly property color accentInk: dusk ? "#11111E"
                                     : (accentWhite && !light) ? "#161124" : "#FFFFFF"
    readonly property color accentSoft: Qt.rgba(accent.r, accent.g, accent.b, light ? 0.10 : 0.14)
    readonly property color accentGlow: Qt.rgba(accent.r, accent.g, accent.b, light ? 0.28 : 0.34)
    // Solid flat accent pills (GTA VI style) rather than busy gradients on small controls.
    readonly property bool accentGradient: false
    readonly property color accentFrom: "#F0B17B"
    readonly property color accentTo: "#EF6FA3"
    readonly property color accentFar: "#BB96F3"
    // 设置 → 背景渐变强度: 0 none, 1 light, 2 medium (default 2 for rich Dusk sunset sky).
    property int backdropLevel: 2
    readonly property string backdropImage: (dusk ? "backdrop-dusk" : light ? "backdrop-light" : "backdrop")
                                          + (backdropLevel === 2 ? "-strong" : "") + ".png"
    // The logo: neon gradient gamepad in dusk, deep graphite in light, original white in classic.
    readonly property string logoImage: dusk ? "logo-dusk.png" : light ? "logo-light.png" : "logo.png"
    readonly property color ok: light ? "#16A34A" : dusk ? "#5ED4B2" : "#3DDC84"
    readonly property color okGlow: light ? Qt.rgba(0.086, 0.639, 0.290, 0.14)
                                  : dusk ? Qt.rgba(0.369, 0.831, 0.698, 0.16) : Qt.rgba(0.239, 0.863, 0.518, 0.16)
    readonly property color warn: light ? "#D97706" : "#F5C84B"
    readonly property color warnGlow: light ? Qt.rgba(0.851, 0.467, 0.024, 0.14) : Qt.rgba(0.961, 0.784, 0.294, 0.16)
    readonly property color err: light ? "#DC2626" : "#FF5D5D"
    readonly property color errGlow: light ? Qt.rgba(0.863, 0.149, 0.149, 0.14) : Qt.rgba(1, 0.365, 0.365, 0.16)
    readonly property color exp: light ? "#7C3AED" : "#B79BFF"
    readonly property color expSoft: light ? Qt.rgba(0.486, 0.227, 0.929, 0.12) : Qt.rgba(0.718, 0.608, 1.0, 0.14)

    // Platform face-button accents are shared by the diagram and key reference.
    readonly property color padCross: "#6F9BE8"
    readonly property color padCircle: "#E86A6F"
    readonly property color padTriangle: "#4CC6A0"
    readonly property color padSquare: "#D58BD1"
    readonly property color padA: "#5CBF6A"
    readonly property color padB: "#E35B50"
    readonly property color padX: "#4C8DE6"
    readonly property color padY: "#E9C341"

    // --- geometry: crisp Linear / Apple precision radii -------------------
    readonly property int rWindow: 8
    readonly property int rCard: 8
    readonly property int rCtl: 6

    // --- motion (--spring / --spring-soft / --out) ------------------------
    property bool reduced: false
    function d(ms) { return reduced ? 0 : ms }

    readonly property int durFast: 150
    readonly property int durNormal: 240
    readonly property int durSlow: 450
    function linearEasing(stops) {
        var out = []
        for (var i = 1; i < stops.length; ++i) {
            var a = stops[i - 1], b = stops[i]
            out.push(a[0] + (b[0] - a[0]) / 3, a[1] + (b[1] - a[1]) / 3,
                     a[0] + (b[0] - a[0]) * 2 / 3, a[1] + (b[1] - a[1]) * 2 / 3,
                     b[0], b[1])
        }
        return out
    }
    readonly property var spring: linearEasing([
        [0, 0], [0.0105, 0.009], [0.021, 0.035], [0.044, 0.141], [0.129, 0.723],
        [0.167, 0.938], [0.202, 1.017], [0.24, 1.043],
        [0.441, 0.99], [0.607, 1.001], [1, 1]])
    readonly property var springSoft: linearEasing([
        [0, 0], [0.016, 0.02], [0.032, 0.08], [0.075, 0.3], [0.17, 0.84],
        [0.25, 1.01], [0.31, 1.025], [0.45, 1.004], [1, 1]])
    readonly property var easeOut: [0.2, 0.8, 0.2, 1.0, 1.0, 1.0]

    // --- type: smooth anti-aliased CJK UI font + disciplined 4-step enterprise scale ---
    readonly property string fontUi: Qt.uiLanguage === "ja" ? "Yu Gothic UI"
                                   : Qt.uiLanguage === "ko" ? "Malgun Gothic"
                                   : Qt.uiLanguage === "zh-TW" ? "Microsoft JhengHei UI" : "Microsoft YaHei UI"
    readonly property var axesDemiBold: ({})
    readonly property var axesMedium: ({})
    readonly property string fontMono: "Consolas"
    // QtRendering avoids jagged 1-bit GDI bitmap aliasing in Qt Quick Software UI mode.
    readonly property int textRender: Text.QtRendering
    readonly property real fsEyebrow: 12
    readonly property real fsSmall: 12
    readonly property real fsBody: 13
    readonly property real fsH3: 14
    readonly property real fsH2: 16
    readonly property real fsH1: 22

    // --- component metrics from the CSS -----------------------------------
    readonly property int ctlHeight: 32
    readonly property int rowMinHeight: 38
    readonly property int switchWidth: 34
    readonly property int switchHeight: 20
    readonly property int switchKnob: 14
    readonly property int sliderKnob: 13
    readonly property int tagHeight: 20
    readonly property int dialogWidth: 640
    readonly property int popoverMinWidth: 220

    // Sanitize raw Windows display device labels (e.g. "\\.\DISPLAY15  2560 x 1600  180 Hz · 2560x1600 · 180Hz")
    // anywhere they appear (dialog dropdown, Home resume card, Pro header, playback bar).
    function cleanDisplayLabel(raw) {
        let s = String(raw || "")
        if (!s.length) return s
        s = s.replace(/\\\\\.\\DISPLAY(\d+)\s+\d+\s*x\s*\d+\s+\d+\s*Hz\s*·\s*(\d+)x(\d+)(?:\s*·\s*(\d+)Hz)?/gi,
            function(_, num, w, h, hz) {
                return hz ? qsTr("显示器 %1 · %2×%3 · %4 Hz").arg(num).arg(w).arg(h).arg(hz)
                          : qsTr("显示器 %1 · %2×%3").arg(num).arg(w).arg(h)
            })
        s = s.replace(/\\\\\.\\DISPLAY(\d+)\s+(\d+)\s*x\s*(\d+)\s+(\d+)\s*Hz/gi,
            function(_, num, w, h, hz) {
                return qsTr("显示器 %1 · %2×%3 · %4 Hz").arg(num).arg(w).arg(h).arg(hz)
            })
        s = s.replace(/(?:\\\\\.\\)?DISPLAY(\d+)/gi, function(_, num) { return qsTr("显示器 %1").arg(num) })
        return s
    }
}
