pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: theme

    // ── Stylix: цвета из palette.json ─────────────────────────────────
    property FileView paletteFile: FileView {
        path: Quickshell.env("HOME") + "/.config/stylix/palette.json"
        watchChanges: true
        onFileChanged: reload()
    }

    function stylixColor(key, fallback) {
        try {
            var obj = JSON.parse(paletteFile.text);
            var raw = obj[key];
            if (raw === undefined && obj.palette) raw = obj.palette[key];
            if (raw === undefined) return fallback;
            if (typeof raw === "string") {
                return raw.charAt(0) === "#" ? raw : ("#" + raw);
            }
            if (raw && typeof raw === "object" && "r" in raw) {
                function h(x) {
                    var s = Math.round(x * 255).toString(16);
                    return s.length < 2 ? "0" + s : s;
                }
                return "#" + h(raw.r) + h(raw.g) + h(raw.b);
            }
            return fallback;
        } catch (e) { return fallback; }
    }

    // Основные фоны
    readonly property color crust:    stylixColor("base00", "#0f1419")
    readonly property color mantle:   stylixColor("base01", "#0b0e14")
    readonly property color base:     stylixColor("base00", "#0f1419")

    // Поверхности
    readonly property color surface0: stylixColor("base02", "#1a1f29")
    readonly property color surface1: stylixColor("base03", "#27303f")
    readonly property color surface2: stylixColor("base03", "#3a4252")

    // Текст и оверлеи
    readonly property color overlay0: stylixColor("base04", "#5c6773")
    readonly property color overlay1: stylixColor("base04", "#6b7684")
    readonly property color subtext0: stylixColor("base05", "#acb6bf")
    readonly property color subtext1: stylixColor("base05", "#b8c2c9")
    readonly property color text:     stylixColor("base06", "#bfbdb6")

        // Акценты (Ayu Dark). mauve/pink ведём на blue, чтобы лаунчер был синим.
    readonly property color rosewater: stylixColor("base07", "#e6b673")
    readonly property color flamingo:  stylixColor("base08", "#f07178")
    readonly property color pink:      stylixColor("base0D", "#59c2ff")  // blue
    readonly property color mauve:     stylixColor("base0D", "#59c2ff")  // blue
    readonly property color red:       stylixColor("base08", "#f07178")
    readonly property color maroon:    stylixColor("base0F", "#f07178")
    readonly property color peach:     stylixColor("base09", "#ffb454")
    readonly property color yellow:    stylixColor("base0A", "#ffd173")
    readonly property color green:     stylixColor("base0B", "#aad94c")
    readonly property color teal:      stylixColor("base0C", "#95e6cb")
    readonly property color sky:       stylixColor("base0C", "#95e6cb")
    readonly property color sapphire:  stylixColor("base0D", "#39bae6")
    readonly property color blue:      stylixColor("base0D", "#59c2ff")
    readonly property color lavender:  stylixColor("base0D", "#59c2ff")

    // Шрифты (в palette.json их нет — константы из stylix.nix)
    readonly property string fontMono: "FiraCode Nerd Font"
    readonly property string fontUI:   "Inter"
}