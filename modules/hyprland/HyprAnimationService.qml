pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Your Hyprland animation presets. The cards list the files in
// ~/.config/hypr/modules/animations and show the one modules/animations.lua requires.
// Picking a card rewrites that require line and reloads Hyprland. The file is the only
// place the choice is stored.
Singleton {
    id: root

    readonly property string dir: "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/modules"

    property var presets: []     // [{ value, label, detail }]
    property string current: ""

    readonly property var details: ({
        anime: "Spring pop-in, soft fades",
        apple: "Pop-in with a smooth slowdown",
        fade: "Overshooting pop-in, longer fades",
        lowbo: "Material springs, sliding workspaces",
        slide: "Quick, very bouncy, sliding"
    })

    // Read the folder and the active line again
    function refresh() {
        list.running = true
        active.running = true
    }

    function apply(name) {
        if (switcher.running || name === root.current) return
        if (!root.presets.some(p => p.value === name)) return
        // Commented lines are left alone; the first change keeps a backup
        switcher.command = ["sh", "-c",
            "f=\"" + root.dir + "/animations.lua\"; [ -e \"$f.bak\" ] || cp \"$f\" \"$f.bak\"; " +
            "sed -i --follow-symlinks -E \"/^[[:space:]]*--/!s/(modules\\.animations\\.)[A-Za-z0-9_-]+/\\1$1/\" \"$f\" && hyprctl reload",
            "sh", name]
        switcher.running = true
    }

    Component.onCompleted: root.refresh()

    Process {
        id: list
        command: ["sh", "-c", "ls \"" + root.dir + "/animations\""]
        stdout: StdioCollector {
            onStreamFinished: root.presets = text.split("\n")
                .filter(file => /^[A-Za-z0-9_-]+\.lua$/.test(file))
                .map(file => {
                    const name = file.slice(0, -4)
                    return {
                        value: name,
                        label: name.charAt(0).toUpperCase() + name.slice(1),
                        detail: root.details[name] ?? file
                    }
                })
        }
    }

    Process {
        id: active
        command: ["sh", "-c", "grep -v '^[[:space:]]*--' \"" + root.dir + "/animations.lua\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const hit = text.match(/modules\.animations\.([A-Za-z0-9_-]+)/)
                root.current = hit ? hit[1] : ""
            }
        }
    }

    Process {
        id: switcher
        onExited: active.running = true
    }
}
