pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../.." as Root

// Window options. Each change rewrites that one value in
// ~/.config/hypr/modules/decoration/window.lua or blur.lua and reloads Hyprland.
// Every other line in those files is left as it is.
Singleton {
    id: root

    // Config key: [file, Lua key]
    readonly property var map: ({
        hyprGapsIn: ["window", "gaps_in"],
        hyprGapsOut: ["window", "gaps_out"],
        hyprBorderSize: ["window", "border_size"],
        hyprRounding: ["window", "rounding"],
        hyprActiveOpacity: ["window", "active_opacity"],
        hyprInactiveOpacity: ["window", "inactive_opacity"],
        hyprDimInactive: ["window", "dim_inactive"],
        hyprDimStrength: ["window", "dim_strength"],
        hyprShadow: ["window", "enabled"],
        hyprShadowRange: ["window", "range"],
        hyprBlur: ["blur", "enabled"],
        hyprBlurSize: ["blur", "size"],
        hyprBlurPasses: ["blur", "passes"]
    })
    property var dirty: ({})

    // shell.qml calls this so changes are seen even before Settings is opened
    function start() {}

    function apply() {
        if (writer.running) { wait.restart(); return }
        // One "file key value" group per changed setting
        const args = []
        for (const key in root.dirty) args.push(root.map[key][0], root.map[key][1], String(Root.Config[key]))
        root.dirty = ({})
        writer.command = ["sh", "-c",
            "d=\"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/modules/decoration\"; changed=; "
            + "while [ $# -ge 3 ]; do f=\"$d/$1.lua\"; old=$(cat \"$f\") || exit 1; "
            + "sed -i --follow-symlinks -E \"s/^([[:space:]]*$2 = )[^,]*,/\\1$3,/\" \"$f\"; "
            + "[ \"$old\" = \"$(cat \"$f\")\" ] || changed=1; shift 3; done; "
            + "[ -z \"$changed\" ] || hyprctl reload", "sh"].concat(args)
        writer.running = true
    }

    Component.onCompleted: {
        for (const key in root.map)
            Root.Config[key + "Changed"].connect(() => { root.dirty[key] = true; wait.restart() })
    }

    // A dragged slider sends many values; write once it pauses
    Timer { id: wait; interval: 250; onTriggered: root.apply() }

    Process { id: writer }
}
