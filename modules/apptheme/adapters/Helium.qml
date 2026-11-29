import QtQuick
import "../../.." as Root

// Helium (a Chromium browser). Writes the browser theme color and color scheme as a managed
// policy, then asks a running Helium to reload its policies. It writes two places:
//  - ~/.config/helium/policies/managed/kuumo-theme.json (no root needed)
//  - /etc/helium/policies/managed/kuumo-theme.json, only if that file already exists and is
//    yours. Make it once with:
//      sudo mkdir -p /etc/helium/policies/managed
//      sudo install -o "$USER" -m 644 /dev/null /etc/helium/policies/managed/kuumo-theme.json
// Check chrome://policy in Helium to see which one it reads. A policy file you own lets any
// program running as you set browser policies, so only make the /etc one if the first fails.
Adapter {
    key: "helium"
    label: "Helium"
    enabled: Root.Config.appThemeHelium

    // The name of Helium's process, and the commands that start it (the first found is used)
    readonly property string processName: "helium"
    readonly property var commands: ["helium-browser", "helium"]

    // $1 policy text, $2 process name, the rest are commands to reload with
    readonly property string script: [
        "text=\"$1\"; proc=\"$2\"; shift 2",
        "user=\"${XDG_CONFIG_HOME:-$HOME/.config}/helium/policies/managed\"",
        "system=\"/etc/helium/policies/managed/kuumo-theme.json\"",
        "wrote=0",
        "if mkdir -p \"$user\" 2>/dev/null; then",
        "  printf \"%s\\n\" \"$text\" > \"$user/kuumo-theme.json.tmp\" && mv \"$user/kuumo-theme.json.tmp\" \"$user/kuumo-theme.json\" && wrote=1",
        "fi",
        "if [ -w \"$system\" ]; then printf \"%s\\n\" \"$text\" > \"$system\" && wrote=1; fi",
        "[ \"$wrote\" = 1 ] || { echo \"could not write a policy file\" >&2; exit 1; }",
        // Reload policies in a browser that is running; never start one
        "pgrep -x \"$proc\" >/dev/null || exit 0",
        "for c in \"$@\"; do",
        "  if command -v \"$c\" >/dev/null 2>&1; then",
        "    timeout 5 \"$c\" --refresh-platform-policy --no-startup-window >/dev/null 2>&1",
        "    exit 0",
        "  fi",
        "done",
        "echo \"no Helium command found to reload its policies\" >&2"
    ].join("\n")

    function apply(p) {
        // One theme color (the browser builds its colors from it) and light or dark
        const policy = JSON.stringify({
            BrowserThemeColor: p.bg,
            BrowserColorScheme: p.dark ? "dark" : "light"
        }, null, 2)
        run(script, [policy, processName].concat(commands))
    }
}