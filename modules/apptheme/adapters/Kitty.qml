import QtQuick
import "../../.." as Root

// Kitty. Writes themes/kuumo.conf in kitty's config folder, adds one line to kitty.conf that
// includes it, and makes every running kitty reload. Switching the adapter off removes that
// line again. A missing kitty.conf is created with just that line, since kitty then has no
// config of its own to hide. The line goes at the end of kitty.conf so its colors win over
// the ones above it.
Adapter {
    key: "kitty"
    label: "Kitty"
    enabled: Root.Config.appThemeKitty

    // Shell helpers both scripts use: kitty's config folder, and the line that includes the theme
    readonly property string helpers: [
        "dir=\"${KITTY_CONFIG_DIRECTORY:-${XDG_CONFIG_HOME:-$HOME/.config}/kitty}\"",
        "conf=\"$dir/kitty.conf\"",
        "line=\"include themes/kuumo.conf\"",
        "mark=\"# kuumo-shell: theme colors (removed when the adapter is switched off)\""
    ].join("\n")

    // $1 is the theme text. No kitty running is fine.
    readonly property string applyScript: helpers + "\n" + [
        "mkdir -p \"$dir/themes\" || exit 1",
        "printf \"%s\\n\" \"$1\" > \"$dir/themes/kuumo.conf.tmp\" && mv \"$dir/themes/kuumo.conf.tmp\" \"$dir/themes/kuumo.conf\" || exit 1",
        "grep -qxF \"$line\" \"$conf\" 2>/dev/null || printf \"\\n%s\\n%s\\n\" \"$mark\" \"$line\" >> \"$conf\"",
        "pkill -USR1 -x kitty || true"
    ].join("\n")

    // Takes the include line out again and makes kitty go back to your own colors
    readonly property string revertScript: helpers + "\n" + [
        "[ -f \"$conf\" ] || exit 0",
        "sed -i --follow-symlinks -e '\\|^# kuumo-shell: theme colors|d' -e '\\|^include themes/kuumo\\.conf$|d' \"$conf\"",
        "pkill -USR1 -x kitty || true"
    ].join("\n")

    function apply(p) {
        const b = p.bright
        const text = [
            "# Written by kuumo-shell. It is rewritten whenever the theme changes.",
            "foreground " + p.fg,
            "background " + p.bg,
            "selection_foreground " + p.fg,
            "selection_background " + p.select,
            "cursor " + p.accent,
            "cursor_text_color " + p.bg,
            "url_color " + p.blue,
            "active_border_color " + p.accent,
            "inactive_border_color " + p.border,
            "bell_border_color " + p.orange,
            "active_tab_foreground " + p.bg,
            "active_tab_background " + p.accent,
            "inactive_tab_foreground " + p.fgMuted,
            "inactive_tab_background " + p.subBg,
            "tab_bar_background " + p.bg,
            "color0 " + p.elevatedBg,
            "color1 " + p.red,
            "color2 " + p.green,
            "color3 " + p.yellow,
            "color4 " + p.blue,
            "color5 " + p.purple,
            "color6 " + p.cyan,
            "color7 " + p.fgSoft,
            "color8 " + p.fgMuted,
            "color9 " + b.red,
            "color10 " + b.green,
            "color11 " + b.yellow,
            "color12 " + b.blue,
            "color13 " + b.purple,
            "color14 " + b.cyan,
            "color15 " + p.fg
        ].join("\n")
        run(applyScript, [text])
    }

    function revert() {
        run(revertScript, [])
    }
}