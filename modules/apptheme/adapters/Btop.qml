import QtQuick
import Quickshell
import "../../.." as Root

// Btop. Writes themes/kuumo.theme in btop's config folder, selects it in btop.conf and makes
// every running btop reload. Switching the adapter off puts back the theme you had. A missing
// btop.conf is never created: btop makes it on its first run.
Adapter {
    key: "btop"
    label: "Btop"
    enabled: Root.Config.appThemeBtop

    // SIGUSR2 reloads btop from this version on; an older btop would be killed by it
    readonly property string minVersion: "1.4.0"
    // The theme you had before, kept so switching off can put it back
    readonly property string previousPath: Quickshell.statePath("btop-previous-theme")

    // Shell helpers both scripts use: where btop keeps its files, the theme btop.conf names
    // now, a way to change it (through symlinks), and the reload
    readonly property string helpers: [
        'dir="${XDG_CONFIG_HOME:-$HOME/.config}/btop"',
        'themes="$dir/themes"; conf="$dir/btop.conf"',
        'current() { grep -m1 "^color_theme" "$conf" 2>/dev/null | cut -d\\" -f2; }',
        'choose_theme() {',
        '  esc=$(printf "%s" "$1" | sed \'s/[\\\\&|]/\\\\&/g\')',
        '  if grep -q "^color_theme" "$conf"; then',
        '    sed -i --follow-symlinks "s|^color_theme *=.*|color_theme = \\"$esc\\"|" "$conf"',
        '  else',
        '    printf "color_theme = \\"%s\\"\\n" "$1" >> "$conf"',
        '  fi',
        '}',
        'reload() {',
        '  have=$(btop --version 2>/dev/null | grep -oE "[0-9]+\\.[0-9]+\\.[0-9]+" | head -n 1)',
        '  [ -n "$have" ] && [ "$(printf "%s\\n%s\\n" "$minv" "$have" | sort -V | head -n 1)" = "$minv" ] && pkill -USR2 -x btop',
        '  true',
        '}'
    ].join("\n")

    // $1 theme text, $2 minimum btop version, $3 file for the previous theme
    readonly property string applyScript: helpers + "\n" + [
        'text="$1"; minv="$2"; prev="$3"',
        'mkdir -p "$themes" || exit 1',
        'printf "%s\\n" "$text" > "$themes/kuumo.theme.tmp" && mv "$themes/kuumo.theme.tmp" "$themes/kuumo.theme" || exit 1',
        'if [ -f "$conf" ]; then',
        '  cur=$(current)',
        '  if [ "$cur" != kuumo ]; then',
        '    if [ -n "$cur" ]; then mkdir -p "$(dirname "$prev")" && printf "%s" "$cur" > "$prev"; fi',
        '    choose_theme kuumo',
        '  fi',
        'fi',
        'reload'
    ].join("\n")

    // $1 file with the previous theme, $2 minimum btop version. Only puts it back if kuumo is
    // still the theme btop uses (you may have chosen another since).
    readonly property string revertScript: helpers + "\n" + [
        'prev="$1"; minv="$2"',
        '[ -f "$conf" ] && [ -f "$prev" ] || exit 0',
        'if [ "$(current)" = kuumo ]; then',
        '  choose_theme "$(cat "$prev")"',
        '  reload',
        'fi',
        'rm -f "$prev"'
    ].join("\n")

    function apply(p) {
        const entry = (name, value) => 'theme[' + name + ']="' + value + '"'
        const text = [
            "# Written by kuumo-shell. It is rewritten whenever the theme changes.",
            entry("main_bg", p.bg),
            entry("main_fg", p.fg),
            entry("title", p.fg),
            entry("hi_fg", p.accent),
            entry("selected_bg", p.select),
            entry("selected_fg", p.fg),
            entry("inactive_fg", p.fgMuted),
            entry("graph_text", p.fgMuted),
            entry("meter_bg", p.elevatedBg),
            entry("proc_misc", p.blue),
            entry("cpu_box", p.line),
            entry("mem_box", p.line),
            entry("net_box", p.line),
            entry("proc_box", p.line),
            entry("div_line", p.border),
            entry("temp_start", p.green),
            entry("temp_mid", p.yellow),
            entry("temp_end", p.red),
            entry("cpu_start", p.green),
            entry("cpu_mid", p.yellow),
            entry("cpu_end", p.red),
            entry("free_start", p.green),
            entry("free_mid", ""),
            entry("free_end", p.cyan),
            entry("cached_start", p.purple),
            entry("cached_mid", ""),
            entry("cached_end", p.pink),
            entry("available_start", p.cyan),
            entry("available_mid", ""),
            entry("available_end", p.blue),
            entry("used_start", p.orange),
            entry("used_mid", ""),
            entry("used_end", p.red),
            entry("download_start", p.blue),
            entry("download_mid", ""),
            entry("download_end", p.cyan),
            entry("upload_start", p.purple),
            entry("upload_mid", ""),
            entry("upload_end", p.pink),
            entry("process_start", p.blue),
            entry("process_mid", p.purple),
            entry("process_end", p.pink)
        ].join("\n")
        run(applyScript, [text, minVersion, previousPath])
    }

    function revert() {
        run(revertScript, [previousPath, minVersion])
    }
}