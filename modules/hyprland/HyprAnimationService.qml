pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../.." as Root

// Applies the Hyprland window animation preset picked in Settings. It never edits your
// Hyprland config: it writes state/hypr-animation.lua, which your config loads with one
// line (see the README), and then reloads Hyprland. An empty choice leaves your own
// animations as they are.
Singleton {
    id: root

    readonly property var presets: [
        { value: "", label: "Your config", detail: "Your own Hyprland animations" },
        { value: "anime", label: "Anime", detail: "Spring pop-in, soft fades" },
        { value: "apple", label: "Apple", detail: "Pop-in with a smooth slowdown" },
        { value: "fade", label: "Fade", detail: "Overshooting pop-in, longer fades" },
        { value: "lowbo", label: "Lowbo", detail: "Material springs, sliding workspaces" },
        { value: "slide", label: "Slide", detail: "Quick, very bouncy, sliding" }
    ]
    readonly property string wanted: Root.Config.hyprAnimation
    // True when no file in ~/.config/hypr mentions our state file yet
    property bool missingHook: false
    property bool pending: false

    // shell.qml calls this so the singleton exists before the setting can change
    function start() {}
    function check() { hook.running = true }

    function apply() {
        if (apply_.running) { root.pending = true; return }
        const name = root.presets.some(p => p.value === root.wanted) ? root.wanted : ""
        const line = name === ""
            ? "-- kuumo: using your own animations"
            : "dofile(\"" + Quickshell.shellPath("hypr/animations/" + name + ".lua") + "\")"
        // Reload only when the file really changes, so a shell restart does not reload Hyprland
        apply_.command = ["sh", "-c",
            "[ \"$(cat \"$2\" 2>/dev/null)\" = \"$1\" ] && exit 0; printf '%s\\n' \"$1\" > \"$2\" && hyprctl reload",
            "sh", line, Quickshell.shellPath("state/hypr-animation.lua")]
        apply_.running = true
    }

    onWantedChanged: root.apply()

    Process {
        id: apply_
        onExited: {
            if (!root.pending) return
            root.pending = false
            Qt.callLater(root.apply)
        }
    }

    Process {
        id: hook
        command: ["sh", "-c", "grep -rqs 'hypr-animation.lua' \"${XDG_CONFIG_HOME:-$HOME/.config}/hypr\""]
        onExited: code => root.missingHook = code !== 0
    }
}
