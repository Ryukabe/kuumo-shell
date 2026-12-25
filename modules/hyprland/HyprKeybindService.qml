pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Your shortcuts: the hl.bind lines of modules/binds.lua and binds/custom.lua. A change
// rewrites only that line; a name is kept at its end as "--@ name". New shortcuts go to
// custom.lua, and the first one makes binds.lua load it.
Singleton {
    id: root

    readonly property string dir: "d=\"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/modules\"; "
    property string mainText: ""
    property string ownText: ""
    readonly property var binds: parse(ownText, "binds/custom.lua").concat(parse(mainText, "binds.lua"))
    property string error: ""

    readonly property string mainMod: (mainText.match(/^local mainMod\s*=\s*"(\w+)"/m) || [])[1] || "SUPER"
    readonly property var categories: ["Kuumo", "Media & System", "Hyprland"]

    // What a new shortcut can do, by group. An "input" entry also needs typed text.
    readonly property var catalog: ({
        "Run": [{ label: "Open app", input: "Program name, like spotify" },
                { label: "Website", input: "https://youtube.com", open: true },
                { label: "Folder", input: "$HOME/Downloads", open: true },
                { label: "Command", input: "notify-send hello" }],
        "Window": [dsp("Close", "window.close()"), dsp("Force kill", "window.kill()"),
                dsp("Float", "window.float({ action = \"toggle\" })"), dsp("Pseudo tile", "window.pseudo()"),
                dsp("Group", "group.toggle()")].concat(["left", "right", "up", "down"].map(d =>
                    dsp("Focus " + d, "focus({ direction = \"" + d + "\" })"))),
        "Workspace": [dsp("Next", "focus({ workspace = \"e+1\" })"), dsp("Previous", "focus({ workspace = \"e-1\" })"),
                dsp("Scratchpad", "workspace.toggle_special(\"magic\")"),
                dsp("To scratchpad", "window.move({ workspace = \"special:magic\" })")],
        "Kuumo": ["launcher", "clipboard", "control", "power", "theme", "wallpaper"]
                .map(m => run(cap(m), "qs ipc call island " + m)).concat(run("Settings", "qs ipc call settings toggle")),
        "System": [run("Next track", "playerctl next"), run("Play / pause", "playerctl play-pause"),
                run("Previous track", "playerctl previous"), run("Screenshot area", "hyprshot -m region"),
                run("Colour picker", "hyprpicker -a -f hex"), run("Clear clipboard history", "cliphist wipe"),
                run("Reload Hyprland", "hyprctl reload")]
    })

    function dsp(label, call) { return { label: label, action: "hl.dsp." + call } }
    function run(label, cmd) { return { label: label, action: exec(cmd) } }

    // Media keys are shown as the F key they sit on; the files keep the real names
    readonly property var fnKeys: ({ XF86AudioMute: "F1", XF86AudioLowerVolume: "F2", XF86AudioRaiseVolume: "F3",
        XF86AudioMicMute: "F4", XF86MonBrightnessDown: "F5", XF86MonBrightnessUp: "F6",
        XF86AudioPrev: "F9", XF86AudioPlay: "F10", XF86AudioPause: "F10", XF86AudioNext: "F11" })
    function shown(combo) { return combo.replace(/XF86\w+/g, k => fnKeys[k] ?? k) }

    function cap(t) { return t.charAt(0).toUpperCase() + t.slice(1) }
    function words(t) { return cap(t.replace(/([a-z])([A-Z])/g, "$1 $2").replace(/[-_]+/g, " ").toLowerCase()) }
    function exec(cmd) { return "hl.dsp.exec_cmd(" + JSON.stringify(cmd) + ")" }

    // The action for a catalog entry that takes typed text
    function typed(entry, value) {
        value = value.trim()
        if (value === "") return ""
        return exec(entry.open ? "xdg-open \"" + value.replace(/"/g, "\\\"") + "\"" : value)
    }

    // A readable name for a shortcut that has none of its own
    function guess(action, isCommand) {
        let m
        if (!isCommand) {
            if ((m = action.match(/^focus\(\{ direction = "(\w+)"/))) return "Focus " + m[1]
            if (/^focus\(\{ workspace/.test(action)) return "Switch workspace"
            if (/^window\.move\(\{ workspace/.test(action)) return "Move window to workspace"
            if ((m = action.match(/^window\.(\w+)/))) return words(m[1]) + " window"
            return words(action.split("(")[0])
        }
        if ((m = action.match(/qs ipc call island (?:command )?(\w+)/))) {
            const titles = { toggle: "Show or hide the island", control: "Open control center", power: "Open power menu" }
            return titles[m[1]] ?? "Open " + words(m[1]).toLowerCase()
        }
        if ((m = action.match(/qs ipc call osd (\w+)/))) return words(m[1])
        if (/qs ipc call settings/.test(action)) return "Open settings"
        if ((m = action.match(/open-default\.sh (\w+)/))) return "Open " + m[1]
        if ((m = action.match(/^playerctl ([\w-]+)/))) return "Media: " + words(m[1]).toLowerCase()
        if (/^hyprshot/.test(action)) return /region/.test(action) ? "Screenshot area" : "Screenshot screen"
        const known = { "hyprctl reload": "Reload Hyprland", "hyprctl kill": "Force close a window",
                        "cliphist wipe": "Clear clipboard history" }
        if (known[action]) return known[action]
        if (/kuumo-shell\.sh stop/.test(action)) return "Restart Kuumo shell"
        if (/^xdg-open /.test(action)) return "Open " + action.slice(9).replace(/"/g, "")
        if (/hyprlock/.test(action)) return "Lock screen"
        if (/wlogout/.test(action)) return "Power menu"
        const program = action.split(" ")[0].split("/").pop().replace(/\.sh$/, "")
        return (/\.sh/.test(action) ? "Run " : "Open ") + words(program).toLowerCase()
    }

    function parse(text, file) {
        const out = []
        text.split("\n").forEach((line, index) => {
            const m = line.match(/^(\s*hl\.bind\()(.+?)(,\s*)(hl\.dsp\..*)\)(\s*--.*)?$/)
            if (!m) return
            const loop = /\bkey\b/.test(m[2])
            const combo = m[2].replace(/mainMod\s*\.\.\s*"/, root.mainMod).replace(/"/g, "")
                .replace(/\s*\.\.\s*key$/, " 1…0")
            const cmd = m[4].match(/^hl\.dsp\.exec_cmd\("((?:[^"\\]|\\.)*)"\)/)
            const action = cmd ? cmd[1].replace(/\\(["\\])/g, "$1")
                : m[4].replace("hl.dsp.", "").replace(/,\s*\{[^{}]*=\s*true[^{}]*\}$/, "")
            const named = (m[5] || "").match(/--@\s*(.*)$/)
            out.push({ id: file + ":" + index, file: file, index: index, combo: combo, action: action,
                       command: !!cmd, loop: loop, name: named ? named[1] : guess(action, !!cmd),
                       showAction: file !== "binds.lua" || !!named,
                       category: /qs ipc call (island|settings)|kuumo-shell/.test(action) ? "Kuumo"
                           : /playerctl|osd|hyprshot|hyprpicker|cliphist|wlogout|hyprlock/.test(action) ? "Media & System" : "Hyprland" })
        })
        return out
    }

    function same(combo) { return combo.toUpperCase().split("+").map(p => p.trim()).sort().join("+") }

    // The keys tidied up, or "" (with the reason in error) when they cannot be used
    function check(combo, ownId) {
        const parts = combo.split("+").map(p => p.trim().toUpperCase())
        const tidy = parts.join(" + ")
        const digit = parts.some(p => /^[0-9]$/.test(p))
        if (parts.some(p => !/^[A-Z0-9_:]+$/.test(p))) error = "Write the keys like SUPER + ALT + N."
        else if (binds.some(b => b.id !== ownId && same(b.combo) === same(tidy))) error = tidy + " is already used."
        else if (digit && /^[0-9]\+(SHIFT\+)?SUPER$/.test(same(tidy))) error = tidy + " switches workspaces."
        else return tidy
        return ""
    }

    // Why a combination should not be used, or "" when it is fine
    function risk(combo) {
        const parts = combo.toUpperCase().split("+").map(p => p.trim())
        const key = parts[parts.length - 1]
        if (parts.length === 1 && /^([A-Z0-9]|SPACE|RETURN|TAB|BACKSPACE|DELETE|LEFT|RIGHT|UP|DOWN|COMMA|PERIOD|SEMICOLON|SLASH|MINUS|EQUAL)$/.test(key))
            return "Add SUPER or another modifier, or " + key + " stops working in every app."
        return ""
    }

    // Save one edited line. keys is Lua source for the first argument.
    function rewrite(bind, keys, action, name) {
        const text = bind.file === "binds.lua" ? mainText : ownText
        const lines = text.split("\n")
        const m = lines[bind.index].match(/^(\s*hl\.bind\()(.+?)(,\s*)(hl\.dsp\..*)\)(\s*--.*)?$/)
        lines[bind.index] = m[1] + (keys ?? m[2]) + m[3] + (action ?? m[4]) + ")"
            + (name === undefined ? (m[5] ?? "") : name ? " --@ " + name : "")
        save(bind.file, text, lines.join("\n"))
    }

    function rebind(bind, combo) {
        if (writer.running) return false
        const tidy = check(combo, bind.id)
        if (tidy === "") return false
        // Keep following mainMod in binds.lua
        const lead = mainMod + " + "
        const keys = bind.file === "binds.lua" && tidy.startsWith(lead.toUpperCase())
            ? "mainMod .. " + JSON.stringify(" + " + tidy.slice(lead.length)) : JSON.stringify(tidy)
        rewrite(bind, keys)
        return true
    }

    // Only the name can be edited; what a shortcut does is left alone
    function rename(bind, name) {
        if (writer.running) return false
        name = name.replace(/[\x00-\x1f]/g, " ").trim()
        rewrite(bind, undefined, undefined, name === guess(bind.action, bind.command) ? "" : name)
        return true
    }

    function setMainMod(mod) {
        if (writer.running || mod === mainMod) return
        save("binds.lua", mainText, mainText.replace(/^(local mainMod\s*=\s*)"\w+"/m, (a, b) => b + "\"" + mod + "\""))
        return true
    }

    // Enter or leave the submap KeyCapture listens in. Makes sure binds.lua loads it first.
    function capture(on) {
        submap.command = ["sh", "-c", dir + (on
            ? "if ! grep -Eqs '^[[:space:]]*require.*modules\\.binds\\.submaps' \"$d/binds.lua\"; then "
              + "mkdir -p \"$d/binds\"; [ -s \"$d/binds/submaps.lua\" ] || "
              + "printf '%s\\n' 'hl.define_submap(\"capture\", function()' '    hl.bind(\"Escape\", hl.dsp.submap(\"reset\"))' 'end)' > \"$d/binds/submaps.lua\"; "
              + "[ -e \"$d/binds.lua.bak\" ] || cp \"$d/binds.lua\" \"$d/binds.lua.bak\"; "
              + "printf '\\n\\nrequire(\"modules.binds.submaps\")\\n' >> \"$d/binds.lua\"; hyprctl reload; fi; "
              + "hyprctl dispatch 'hl.dsp.submap(\"capture\")'"
            : "hyprctl dispatch 'hl.dsp.submap(\"reset\")'")]
        submap.running = true
        if (on) reread.restart()
    }

    Process { id: submap }
    // The first capture may have added a line to binds.lua
    Timer { id: reread; interval: 600; onTriggered: root.refresh() }

    function add(name, combo, action) {
        if (writer.running) return false
        const tidy = check(combo, "")
        if (tidy === "") return false
        if (action === "") { error = "Choose what the shortcut does."; return false }
        name = name.replace(/[\x00-\x1f]/g, " ").trim()
        const line = "hl.bind(" + JSON.stringify(tidy) + ", " + action + ")" + (name ? " --@ " + name : "")
        save("binds/custom.lua", ownText, ownText.replace(/\n*$/, "\n") + line + "\n")
        return true
    }

    function remove(bind) {
        if (writer.running || bind.file === "binds.lua") return
        save(bind.file, ownText, ownText.split("\n").filter((l, i) => i !== bind.index).join("\n"))
        return true
    }

    // Writes only if the file is still what was read, and keeps one backup
    function save(file, before, after) {
        error = ""
        writer.command = ["sh", "-c", dir
            + "f=\"$d/$1\"; mkdir -p \"$d/binds\"; touch \"$f\"; "
            + "[ \"$(cat \"$f\")\" = \"$(printf '%s' \"$2\")\" ] || exit 3; "
            + "[ -e \"$f.bak\" ] || cp \"$f\" \"$f.bak\"; printf '%s' \"$3\" > \"$f\" || exit 1; "
            + "if [ \"$1\" != binds.lua ] && ! grep -Eqs '^[[:space:]]*require.*modules\\.binds\\.custom' \"$d/binds.lua\"; then "
            + "[ -e \"$d/binds.lua.bak\" ] || cp \"$d/binds.lua\" \"$d/binds.lua.bak\"; "
            + "printf '\\n\\nrequire(\"modules.binds.custom\")\\n' >> \"$d/binds.lua\"; fi; hyprctl reload",
            "sh", file, before, after]
        writer.running = true
    }

    function refresh() { main.running = true; own.running = true }

    Process {
        id: main
        command: ["sh", "-c", root.dir + "cat \"$d/binds.lua\""]
        stdout: StdioCollector { onStreamFinished: root.mainText = text }
    }

    Process {
        id: own
        command: ["sh", "-c", root.dir + "cat \"$d/binds/custom.lua\""]
        stdout: StdioCollector { onStreamFinished: root.ownText = text }
    }

    Process {
        id: writer
        onExited: code => {
            if (code === 3) root.error = "The file changed outside Settings. Try again."
            else if (code !== 0) root.error = "Could not save or reload."
            root.refresh()
        }
    }
}
