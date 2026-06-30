pragma Singleton
import QtQuick

QtObject {
    // ── Palette (Catppuccin Mocha) ──────────────────────────────────────────
    readonly property color bg:        "#1e1e2e"
    readonly property color surface:   "#313244"
    readonly property color overlay:   "#45475a"
    readonly property color text:      "#cdd6f4"
    readonly property color subtext:   "#a6adc8"
    readonly property color accent:    "#cba6f7"
    readonly property color green:     "#a6e3a1"
    readonly property color red:       "#f38ba8"
    readonly property color yellow:    "#f9e2af"

    // ── Typography ──────────────────────────────────────────────────────────
    readonly property string font:     "JetBrainsMono Nerd Font"
    readonly property int fontSizeS:   11
    readonly property int fontSizeM:   13
    readonly property int fontSizeL:   15

    // ── Bar layout ──────────────────────────────────────────────────────────
    readonly property int barHeight:   36
    readonly property int barGap:      8        // gap between bar and screen edges
    readonly property int barRadius:   18       // fully rounded pill ends

    // ── Surfaces ────────────────────────────────────────────────────────────
    readonly property int radius:      10
    readonly property int spacing:     8
    readonly property int padding:     12
    readonly property real panelOpacity: 0.92

    // ── Animation durations (ms) ─────────────────────────────────────────
    readonly property int animFast:    100
    readonly property int animMed:     220
    readonly property int animSlow:    320
}
