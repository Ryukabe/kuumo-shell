pragma Singleton
import QtQuick
import Quickshell
import "../.." as Root
import "../../styles"
import "../../state"
import "../theme"
import "adapters"

// Recolors other apps to match the theme you have kept. Each app has an adapter (adapters/):
// it turns the palette into that app's own color file and tells the running app to reload.
// The kept theme is used, not the one being previewed. While the theme or wallpaper switcher
// is open nothing is applied, and the colors must stay the same for appThemeDelayMs first.
Singleton {
    id: root

    // Reading this from the IPC handler starts the service with the shell
    readonly property bool started: true

    // ── How the extra colors are worked out ──
    readonly property real accentLightFactor: 1.2   // accentLight: the accent, lighter
    readonly property real selectMix: 0.30          // select: how much accent is mixed into subBg
    readonly property real softMix: 0.5             // fgSoft and line: halfway between two colors
    readonly property real brightFactor: 1.25       // the bright terminal colors

    // ── The colors apps get ──
    // committedId is the saved theme; a preview changes Config.theme but not this
    readonly property var source: Theme.presetMap[ThemeService.committedId]
        ?? Theme.presetMap[Root.Config.theme] ?? Theme.active
    readonly property var palette: root.makePalette(root.source)
    readonly property string signature: JSON.stringify(root.palette)

    // "#rrggbb" from a color
    function hex(c) {
        const part = v => Math.round(v * 255).toString(16).padStart(2, "0")
        return "#" + part(c.r) + part(c.g) + part(c.b)
    }

    // `over` laid on `under` with the given strength (0..1)
    function blend(under, over, strength) {
        return Qt.tint(under, Qt.rgba(over.r, over.g, over.b, strength))
    }

    function makePalette(src) {
        const orange = src.orange ?? src.yellow
        const pink = src.pink ?? src.purple
        const bright = c => root.hex(Qt.lighter(c, root.brightFactor))
        return {
            dark: src.darkMode,
            bg: root.hex(src.bg),
            subBg: root.hex(src.subBg),
            elevatedBg: root.hex(src.elevatedBg),
            border: root.hex(src.border),
            fgMuted: root.hex(src.fgMuted),
            fg: root.hex(src.fg),
            accent: root.hex(src.accent),
            red: root.hex(src.red),
            orange: root.hex(orange),
            yellow: root.hex(src.yellow),
            green: root.hex(src.green),
            cyan: root.hex(src.cyan),
            blue: root.hex(src.blue),
            purple: root.hex(src.purple),
            pink: root.hex(pink),
            accentLight: root.hex(Qt.lighter(src.accent, root.accentLightFactor)),
            select: root.hex(root.blend(src.subBg, src.accent, root.selectMix)),
            fgSoft: root.hex(root.blend(src.fgMuted, src.fg, root.softMix)),
            line: root.hex(root.blend(src.border, src.fgMuted, root.softMix)),
            bright: {
                red: bright(src.red),
                green: bright(src.green),
                yellow: bright(src.yellow),
                blue: bright(src.blue),
                purple: bright(src.purple),
                cyan: bright(src.cyan)
            }
        }
    }

    // ── The apps ──
    // To add an app: make an adapter in adapters/, list it in adapters/qmldir, and add it here
    Kitty { id: kitty }
    Btop { id: btop }
    Gtk3 { id: gtk3 }
    Helium { id: helium }
    Zen { id: zen }
    Vscode { id: vscode }
    readonly property var adapters: [kitty, btop, gtk3, helium, zen, vscode]

    // ── When to apply ──
    // While a switcher is open the colors change with every card you move over
    readonly property bool previewing: IslandState.theme || IslandState.wallpaper
    readonly property string enabledKeys: root.adapters.filter(a => a.enabled).map(a => a.key).join(",")

    onSignatureChanged: root.schedule()
    onEnabledKeysChanged: root.schedule()
    onPreviewingChanged: {
        if (root.previewing) delay.stop()
        else root.schedule()
    }

    Component.onCompleted: root.schedule()

    Timer {
        id: delay
        interval: Root.Config.appThemeDelayMs
        onTriggered: root.run(false)
    }

    function schedule() {
        if (!root.previewing) delay.restart()
    }

    // Recolors every enabled app whose colors are out of date (force: all of them)
    function run(force) {
        if (root.previewing) return
        for (const adapter of root.adapters) {
            if (!adapter.enabled) {
                // Just switched off: let the adapter undo what it changed
                if (adapter.applied !== "") {
                    if (typeof adapter.revert === "function") adapter.revert()
                    adapter.applied = ""
                }
                continue
            }
            if (!force && adapter.applied === root.signature) continue
            adapter.applied = root.signature
            adapter.apply(root.palette)
        }
    }

    // For `qs ipc call apptheme apply`
    function applyNow() { root.run(true) }
}