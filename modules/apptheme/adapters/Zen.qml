import QtQuick
import "../../.." as Root

// Zen browser, through Pywalfox. Writes the colors in pywal's format (the files Pywalfox
// reads) and runs `pywalfox update`. Needs, once:
//   pipx install pywalfox
//   pywalfox install --manifest-path ~/.mozilla/native-messaging-hosts
//   the Pywalfox add-on installed in Zen
// This overwrites pywal's own colors in ~/.cache/wal, so do not switch it on if you use pywal.
Adapter {
    key: "zen"
    label: "Zen"
    enabled: Root.Config.appThemeZen

    // $1 is the 16-line colors file, $2 the colors.json text
    readonly property string script: [
        "cache=\"${XDG_CACHE_HOME:-$HOME/.cache}/wal\"",
        "mkdir -p \"$cache\" || exit 1",
        "printf \"%s\\n\" \"$1\" > \"$cache/colors.tmp\" && mv \"$cache/colors.tmp\" \"$cache/colors\" || exit 1",
        "printf \"%s\\n\" \"$2\" > \"$cache/colors.json.tmp\" && mv \"$cache/colors.json.tmp\" \"$cache/colors.json\" || exit 1",
        // pipx puts pywalfox here, which the shell's PATH may not include
        "PATH=\"$PATH:$HOME/.local/bin\"",
        "command -v pywalfox >/dev/null 2>&1 || { echo \"pywalfox not found: run pipx install pywalfox, then pywalfox install\" >&2; exit 0; }",
        "timeout 10 pywalfox update >/dev/null 2>&1 || true"
    ].join("\n")

    function apply(p) {
        const b = p.bright
        // pywal's order: color0 is the background, color15 the text
        const list = [
            p.bg, p.red, p.green, p.yellow, p.blue, p.purple, p.cyan, p.fgSoft,
            p.fgMuted, b.red, b.green, b.yellow, b.blue, b.purple, b.cyan, p.fg
        ]
        const colors = {}
        list.forEach((value, index) => { colors["color" + index] = value })

        const json = JSON.stringify({
            wallpaper: Root.Config.wallpaperDir + Root.Config.wallpaper,
            alpha: "100",
            special: { background: p.bg, foreground: p.fg, cursor: p.accent },
            colors: colors
        }, null, 2)

        run(script, [list.join("\n"), json])
    }
}