import QtQuick
import "../../.." as Root

// VS Code and VSCodium. Keeps one marked block at the top of each settings.json that
// holds workbench.colorCustomizations (the whole UI plus the terminal) and
// editor.tokenColorCustomizations (syntax colors). VS Code applies both live. Only folders
// that already exist are touched. The block is the only part rewritten, so your own
// settings and comments stay as they are. Switching the adapter off removes the block.
// If settings.json already has its own colorCustomizations outside the block, that file is
// skipped, because two copies of one key would fight.
Adapter {
    key: "vscode"
    label: "VS Code / VSCodium"
    enabled: Root.Config.appThemeVscode

    // Shell helper both scripts use: edit <settings.json> <block text, or empty to remove>
    readonly property string helpers: [
        "edit() {",
        "python3 - \"$1\" \"$2\" <<'PY'",
        "import os, re, sys",
        "path, block = os.path.realpath(sys.argv[1]), sys.argv[2]",
        "B = '// kuumo-shell: begin (theme colors, removed when the adapter is switched off)'",
        "E = '// kuumo-shell: end'",
        "try:",
        "    s = open(path).read()",
        "except FileNotFoundError:",
        "    s = ''",
        "s = re.sub(r'[ \\t]*// kuumo-shell: begin.*?// kuumo-shell: end[ \\t]*\\n?', '', s, flags=re.S)",
        "if block:",
        "    if 'workbench.colorCustomizations' in s or 'editor.tokenColorCustomizations' in s:",
        "        sys.stderr.write('kuumo-shell: ' + path + ' has its own colorCustomizations, skipped\\n')",
        "        sys.exit(0)",
        "    new = B + '\\n' + block + '\\n' + E",
        "    m = re.search(r'^\\s*\\{', s, re.M)",
        "    if m:",
        "        s = s[:m.end()] + '\\n' + new + s[m.end():]",
        "    elif s.strip() == '':",
        "        s = '{\\n' + new + '\\n}\\n'",
        "    else:",
        "        sys.exit(0)",
        "tmp = path + '.kuumo.tmp'",
        "open(tmp, 'w').write(s)",
        "os.replace(tmp, path)",
        "PY",
        "}",
        "cfg=\"${XDG_CONFIG_HOME:-$HOME/.config}\"",
        "dirs=\"$cfg/Code/User $cfg/VSCodium/User $cfg/Code - OSS/User $HOME/.var/app/com.visualstudio.code/config/Code/User $HOME/.var/app/com.vscodium.codium/config/VSCodium/User\"",
        "each() {",
        "IFS='|'",
        "for d in \"$cfg/Code/User\" \"$cfg/VSCodium/User\" \"$cfg/Code - OSS/User\" \"$HOME/.var/app/com.visualstudio.code/config/Code/User\" \"$HOME/.var/app/com.vscodium.codium/config/VSCodium/User\"; do",
        "[ -d \"$d\" ] && edit \"$d/settings.json\" \"$1\"",
        "done",
        "return 0",
        "}"
    ].join("\n")

    // $1 is the block text
    readonly property string applyScript: helpers + "\neach \"$1\""
    readonly property string revertScript: helpers + "\neach \"\""

    function pretty(o) {
        return JSON.stringify(o, null, 4).replace(/\n/g, "\n    ")
    }

    function apply(p) {
        const b = p.bright
        const a = (c, alpha) => c + alpha
        const two = Root.Config.appThemeVscodeStyle === "two"
        const chrome = p.bg
        const editorBg = two ? p.subBg : p.bg

        const ui = {
            "focusBorder": p.accent,
            "foreground": p.fg,
            "descriptionForeground": p.fgMuted,
            "errorForeground": p.red,
            "icon.foreground": p.fgSoft,
            "selection.background": a(p.accent, "66"),
            "textLink.foreground": p.blue,
            "textLink.activeForeground": b.blue,
            "textCodeBlock.background": p.elevatedBg,
            "widget.shadow": "#00000040",

            "editor.background": editorBg,
            "editor.foreground": p.fg,
            "editor.selectionBackground": p.select,
            "editor.inactiveSelectionBackground": a(p.select, "80"),
            "editor.selectionHighlightBackground": a(p.accent, "26"),
            "editor.wordHighlightBackground": a(p.accent, "26"),
            "editor.findMatchBackground": a(p.orange, "66"),
            "editor.findMatchHighlightBackground": a(p.orange, "33"),
            "editor.lineHighlightBackground": p.elevatedBg,
            "editor.rangeHighlightBackground": a(p.accent, "1a"),
            "editorCursor.foreground": p.accent,
            "editorLineNumber.foreground": p.fgMuted,
            "editorLineNumber.activeForeground": p.fg,
            "editorIndentGuide.background1": p.border,
            "editorIndentGuide.activeBackground1": p.fgMuted,
            "editorWhitespace.foreground": p.border,
            "editorBracketMatch.background": a(p.accent, "33"),
            "editorBracketMatch.border": p.accent,
            "editorGutter.background": editorBg,
            "editorWidget.background": p.elevatedBg,
            "editorWidget.border": p.border,
            "editorSuggestWidget.background": p.elevatedBg,
            "editorSuggestWidget.selectedBackground": p.select,
            "editorHoverWidget.background": p.elevatedBg,
            "editorError.foreground": p.red,
            "editorWarning.foreground": p.yellow,
            "editorInfo.foreground": p.blue,
            "editorHint.foreground": p.green,

            "diffEditor.insertedTextBackground": a(p.green, "26"),
            "diffEditor.removedTextBackground": a(p.red, "26"),
            "gitDecoration.modifiedResourceForeground": p.yellow,
            "gitDecoration.addedResourceForeground": p.green,
            "gitDecoration.untrackedResourceForeground": p.green,
            "gitDecoration.deletedResourceForeground": p.red,
            "gitDecoration.ignoredResourceForeground": p.fgMuted,
            "gitDecoration.conflictingResourceForeground": p.orange,

            "activityBar.background": chrome,
            "activityBar.foreground": p.fg,
            "activityBar.inactiveForeground": p.fgMuted,
            "activityBar.border": p.border,
            "activityBar.activeBorder": p.accent,
            "activityBarBadge.background": p.accent,
            "activityBarBadge.foreground": p.bg,

            "sideBar.background": chrome,
            "sideBar.foreground": p.fgSoft,
            "sideBar.border": p.border,
            "sideBarTitle.foreground": p.fg,
            "sideBarSectionHeader.background": chrome,
            "sideBarSectionHeader.foreground": p.fg,

            "list.activeSelectionBackground": p.select,
            "list.activeSelectionForeground": p.fg,
            "list.inactiveSelectionBackground": p.elevatedBg,
            "list.hoverBackground": p.elevatedBg,
            "list.highlightForeground": p.accent,
            "list.focusBackground": p.select,

            "titleBar.activeBackground": chrome,
            "titleBar.activeForeground": p.fg,
            "titleBar.inactiveBackground": chrome,
            "titleBar.inactiveForeground": p.fgMuted,
            "titleBar.border": p.border,

            "menu.background": p.elevatedBg,
            "menu.foreground": p.fg,
            "menu.selectionBackground": p.select,
            "menu.selectionForeground": p.fg,
            "menubar.selectionBackground": p.elevatedBg,

            "tab.activeBackground": editorBg,
            "tab.activeForeground": p.fg,
            "tab.activeBorderTop": p.accent,
            "tab.inactiveBackground": chrome,
            "tab.inactiveForeground": p.fgMuted,
            "tab.hoverBackground": p.elevatedBg,
            "tab.border": p.border,
            "editorGroupHeader.tabsBackground": chrome,
            "editorGroup.border": p.border,
            "breadcrumb.foreground": p.fgMuted,
            "breadcrumb.focusForeground": p.fg,
            "breadcrumb.activeSelectionForeground": p.fg,

            "panel.background": editorBg,
            "panel.border": p.border,
            "panelTitle.activeForeground": p.fg,
            "panelTitle.activeBorder": p.accent,
            "panelTitle.inactiveForeground": p.fgMuted,

            "statusBar.background": chrome,
            "statusBar.foreground": p.fgSoft,
            "statusBar.border": p.border,
            "statusBar.noFolderBackground": chrome,
            "statusBar.debuggingBackground": p.orange,
            "statusBar.debuggingForeground": p.bg,
            "statusBarItem.hoverBackground": p.elevatedBg,
            "statusBarItem.remoteBackground": p.accent,
            "statusBarItem.remoteForeground": p.bg,

            "input.background": p.elevatedBg,
            "input.foreground": p.fg,
            "input.border": p.border,
            "input.placeholderForeground": p.fgMuted,
            "inputOption.activeBorder": p.accent,
            "dropdown.background": p.elevatedBg,
            "dropdown.foreground": p.fg,
            "dropdown.border": p.border,
            "button.background": p.accent,
            "button.foreground": p.bg,
            "button.hoverBackground": b.blue,
            "button.secondaryBackground": p.elevatedBg,
            "button.secondaryForeground": p.fg,
            "badge.background": p.accent,
            "badge.foreground": p.bg,
            "checkbox.background": p.elevatedBg,
            "checkbox.border": p.border,

            "scrollbarSlider.background": a(p.fgMuted, "40"),
            "scrollbarSlider.hoverBackground": a(p.fgMuted, "66"),
            "scrollbarSlider.activeBackground": a(p.fgMuted, "80"),
            "minimap.background": editorBg,
            "minimap.selectionHighlight": p.accent,
            "progressBar.background": p.accent,

            "peekView.border": p.accent,
            "peekViewEditor.background": editorBg,
            "peekViewResult.background": p.elevatedBg,
            "peekViewTitle.background": p.elevatedBg,

            "notifications.background": p.elevatedBg,
            "notifications.foreground": p.fg,
            "notifications.border": p.border,
            "notificationCenterHeader.background": chrome,
            "quickInput.background": p.elevatedBg,
            "quickInput.foreground": p.fg,
            "quickInputList.focusBackground": p.select,
            "pickerGroup.foreground": p.accent,
            "settings.headerForeground": p.fg,
            "settings.modifiedItemIndicator": p.accent,

            "terminal.background": editorBg,
            "terminal.foreground": p.fg,
            "terminalCursor.foreground": p.accent,
            "terminal.selectionBackground": p.select,
            "terminal.ansiBlack": p.elevatedBg,
            "terminal.ansiRed": p.red,
            "terminal.ansiGreen": p.green,
            "terminal.ansiYellow": p.yellow,
            "terminal.ansiBlue": p.blue,
            "terminal.ansiMagenta": p.purple,
            "terminal.ansiCyan": p.cyan,
            "terminal.ansiWhite": p.fgSoft,
            "terminal.ansiBrightBlack": p.fgMuted,
            "terminal.ansiBrightRed": b.red,
            "terminal.ansiBrightGreen": b.green,
            "terminal.ansiBrightYellow": b.yellow,
            "terminal.ansiBrightBlue": b.blue,
            "terminal.ansiBrightMagenta": b.purple,
            "terminal.ansiBrightCyan": b.cyan,
            "terminal.ansiBrightWhite": p.fg
        }

        const rule = (scope, color, style) => style
            ? { scope: scope, settings: { foreground: color, fontStyle: style } }
            : { scope: scope, settings: { foreground: color } }

        const tokens = {
            textMateRules: [
                rule(["comment", "punctuation.definition.comment"], p.fgMuted, "italic"),
                rule(["string", "string.quoted"], p.green),
                rule(["constant.numeric", "constant.language", "constant.character"], p.orange),
                rule(["keyword", "storage", "storage.type", "storage.modifier"], p.purple),
                rule(["keyword.operator", "punctuation"], p.fgSoft),
                rule(["entity.name.function", "support.function", "meta.function-call"], p.blue),
                rule(["entity.name.type", "entity.name.class", "support.class", "support.type"], p.yellow),
                rule(["variable", "variable.other"], p.fg),
                rule(["variable.parameter"], p.orange),
                rule(["variable.language", "entity.name.tag"], p.red),
                rule(["entity.other.attribute-name", "support.type.property-name"], p.cyan),
                rule(["string.regexp", "constant.character.escape"], p.cyan),
                rule(["markup.heading", "entity.name.section"], p.accent, "bold"),
                rule(["markup.bold"], p.orange, "bold"),
                rule(["markup.italic"], p.purple, "italic"),
                rule(["markup.inline.raw", "markup.fenced_code"], p.green),
                rule(["markup.underline.link"], p.blue),
                rule(["invalid"], p.red)
            ]
        }

        const block = "    \"workbench.colorCustomizations\": " + pretty(ui) + ",\n"
            + "    \"editor.tokenColorCustomizations\": " + pretty(tokens) + ","
        run(applyScript, [block])
    }

    function revert() {
        run(revertScript, [])
    }
}