import QtQuick
import Quickshell
import "../../.." as Root

// GTK3: Thunar and every other GTK3 app. Builds a theme from adw-gtk3, the shell's colors and
// Thunar's own rules (kuumo-thunar.css), and switches gtk-theme to it. GTK3 apps only reload
// when the theme NAME changes, so the theme is written into whichever of kuumo-a and kuumo-b
// is not in use. This changes your gtk-theme setting; switching the adapter off puts the
// theme you had back. Needs the adw-gtk-theme package.
Adapter {
    key: "gtk3"
    label: "GTK3"
    enabled: Root.Config.appThemeGtk3

    readonly property string baseDark: "adw-gtk3-dark"
    readonly property string baseLight: "adw-gtk3"
    // Thunar's rules, pasted into the theme after the named colors
    readonly property string cssPath: Quickshell.shellDir + "/modules/apptheme/adapters/kuumo-thunar.css"
    // The theme you had before, kept so switching off can put it back
    readonly property string previousPath: Quickshell.statePath("gtk3-previous-theme")

    // $1 base theme, $2 named colors, $3 Thunar css, $4 file for the previous theme
    readonly property string applyScript: [
        'base="$1"; colors="$2"; css="$3"; prev="$4"',
        'command -v gsettings >/dev/null || { echo "gsettings not found" >&2; exit 1; }',
        'themes="${XDG_DATA_HOME:-$HOME/.local/share}/themes"',
        // Where the base theme is installed
        'basedir=""',
        'for d in "$themes" /usr/share/themes; do',
        '  [ -f "$d/$base/gtk-3.0/gtk.css" ] && { basedir="$d"; break; }',
        'done',
        '[ -n "$basedir" ] || { echo "GTK theme $base is not installed (package adw-gtk-theme)" >&2; exit 1; }',
        'cur=$(gsettings get org.gnome.desktop.interface gtk-theme | tr -d "\\047")',
        // Keep your own theme the first time, so it can be put back
        'case "$cur" in',
        '  kuumo-a|kuumo-b) ;;',
        '  *) mkdir -p "$(dirname "$prev")" && printf "%s" "$cur" > "$prev" ;;',
        'esac',
        // Write into the copy that is not in use: a new name makes running apps reload
        'if [ "$cur" = kuumo-a ]; then n=b; else n=a; fi',
        't="$themes/kuumo-$n"',
        'mkdir -p "$t/gtk-3.0" || exit 1',
        'printf "[Desktop Entry]\\nType=X-GNOME-Metatheme\\nName=kuumo-%s\\n\\n[X-GNOME-Metatheme]\\nGtkTheme=kuumo-%s\\n" "$n" "$n" > "$t/index.theme"',
        '{',
        '  printf "@import url(\\"file://%s/%s/gtk-3.0/gtk.css\\");\\n" "$basedir" "$base"',
        '  printf "%s\\n" "$colors"',
        '  [ -f "$css" ] && cat "$css"',
        '  true',
        '} > "$t/gtk-3.0/gtk.css.tmp" && mv "$t/gtk-3.0/gtk.css.tmp" "$t/gtk-3.0/gtk.css" || exit 1',
        'gsettings set org.gnome.desktop.interface gtk-theme "kuumo-$n"'
    ].join("\n")

    // $1 is the file with the previous theme. Only puts it back if kuumo's theme is still the
    // one in use (you may have chosen another since).
    readonly property string revertScript: [
        'prev="$1"',
        '[ -f "$prev" ] || exit 0',
        'cur=$(gsettings get org.gnome.desktop.interface gtk-theme | tr -d "\\047")',
        'case "$cur" in',
        '  kuumo-a|kuumo-b) gsettings set org.gnome.desktop.interface gtk-theme "$(cat "$prev")" ;;',
        'esac',
        'rm -f "$prev"'
    ].join("\n")

    // The named colors: the ones adw-gtk3 colors its windows with, and the ones the Thunar css uses
    function namedColors(p) {
        const define = (name, value) => "@define-color " + name + " " + value + ";"
        return [
            define("theme_bg_color", p.bg),
            define("theme_fg_color", p.fg),
            define("theme_base_color", p.subBg),
            define("theme_text_color", p.fg),
            define("theme_selected_bg_color", p.accent),
            define("theme_selected_fg_color", p.bg),
            define("theme_unfocused_bg_color", p.bg),
            define("theme_unfocused_fg_color", p.fgMuted),
            define("theme_tooltip_bg_color", p.subBg),
            define("theme_tooltip_fg_color", p.fg),
            define("content_view_bg", p.subBg),
            define("insensitive_bg_color", p.bg),
            define("insensitive_fg_color", p.fgMuted),
            define("borders", p.border),
            define("unfocused_borders", p.border),
            define("wm_bg", p.subBg),
            define("wm_unfocused_bg", p.bg),
            define("kuumo_bg", p.bg),
            define("kuumo_fg", p.fg),
            define("kuumo_surface", p.subBg),
            define("kuumo_accent", p.accent),
            define("kuumo_accent_light", p.accentLight),
            define("kuumo_select", p.select),
            define("kuumo_muted", p.fgMuted),
            define("kuumo_border", p.border),
            define("kuumo_red", p.red),
            define("kuumo_orange", p.orange),
            define("kuumo_yellow", p.yellow),
            define("kuumo_green", p.green),
            define("kuumo_cyan", p.cyan),
            define("kuumo_blue", p.blue),
            define("kuumo_purple", p.purple),
            define("kuumo_pink", p.pink)
        ].join("\n")
    }

    function apply(p) {
        run(applyScript, [p.dark ? baseDark : baseLight, namedColors(p), cssPath, previousPath])
    }

    function revert() {
        run(revertScript, [previousPath])
    }
}