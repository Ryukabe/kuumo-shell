pragma Singleton

import QtQuick
import Quickshell

// Every page of the Settings window. Adding a page means adding one entry here.
Singleton {
    // The sidebar groups, top to bottom. A group with no title gets no label.
    readonly property var groups: [
        { id: "top", title: "" },
        { id: "shell", title: "Shell" },
        { id: "devices", title: "Devices" },
        { id: "looks", title: "Personalization" },
        { id: "system", title: "System" }
    ]

    // id: used in code and over IPC. file: the page component inside pages/.
    // group: the sidebar group. parent: set on a sub-page (the id of its page); sub-pages
    // are not in the sidebar, and subtitle is shown on the row that opens them.
    readonly property var pages: [
        { id: "home", group: "top", title: "Home", icon: "home", file: "HomeSettings.qml",
          keywords: "welcome overview start" },

        { id: "island", group: "shell", title: "Island", icon: "web_asset", file: "IslandSettings.qml",
          keywords: "halo glow moonlight pill clock extended" },
        { id: "island-workspaces", parent: "island", title: "Workspaces", icon: "grid_view", file: "IslandWorkspacesSettings.qml",
          subtitle: "How many workspace dots show", keywords: "dots workspace" },
        { id: "island-music", parent: "island", title: "Music player", icon: "music_note", file: "IslandMusicSettings.qml",
          subtitle: "Which way scrolling skips tracks", keywords: "media song track" },

        { id: "control-center", group: "shell", title: "Control Center", icon: "tune", file: "ControlCenterSettings.qml",
          keywords: "volume brightness tiles sliders keys" },
        { id: "control-nightlight", parent: "control-center", title: "Night Light", icon: "dark_mode", file: "NightLightSettings.qml",
          subtitle: "Temperature range and dimming", keywords: "warm kelvin gamma" },
        { id: "control-kdeconnect", parent: "control-center", title: "KDE Connect", icon: "smartphone", file: "KdeConnectSettings.qml",
          subtitle: "Phone battery, warnings and files", keywords: "phone" },

        { id: "launcher", group: "shell", title: "Launcher", icon: "search", file: "LauncherSettings.qml",
          keywords: "apps search calculator converter emoji commands" },
        { id: "launcher-files", parent: "launcher", title: "Files and web", icon: "folder", file: "LauncherFilesSettings.qml",
          subtitle: "Where files are searched and which search engine", keywords: "fd hidden engine browser" },

        { id: "clipboard", group: "shell", title: "Clipboard", icon: "content_paste", file: "ClipboardSettings.qml",
          keywords: "history copy paste pins images" },
        { id: "notifications", group: "shell", title: "Notifications", icon: "notifications", file: "NotificationsSettings.qml",
          keywords: "toast popups focus sound dismiss" },

        { id: "display", group: "devices", title: "Display", icon: "brightness_6", file: "DisplaySettings.qml",
          keywords: "screen" },

        { id: "keybinds", group: "devices", title: "Keybinds", icon: "keyboard", file: "KeybindsSettings.qml",
          keywords: "shortcut hotkey keyboard bind" },

        { id: "appearance", group: "looks", title: "Appearance", icon: "palette", file: "AppearanceSettings.qml",
          keywords: "theme colors color dark moon glow" },
        { id: "appearance-custom", parent: "appearance", title: "Custom theme", icon: "format_paint", file: "CustomThemeSettings.qml",
          subtitle: "Set your own colors", keywords: "hex color" },
        { id: "appearance-apps", parent: "appearance", title: "App colors", icon: "apps", file: "AppColorsSettings.qml",
          subtitle: "Apps that follow the theme", keywords: "kitty btop thunar gtk helium zen vscode" },
        { id: "appearance-wallpaper", parent: "appearance", title: "Wallpaper", icon: "wallpaper", file: "WallpaperSettings.qml",
          subtitle: "Transitions and adding wallpapers", keywords: "background image drop" },
        { id: "animations", group: "looks", title: "Animations", icon: "animation", file: "AnimationSettings.qml",
          keywords: "motion speed bounce spring fade slow fast smooth" },

        { id: "windows", group: "looks", title: "Windows", icon: "select_window", file: "WindowsSettings.qml",
          keywords: "hyprland gaps border rounding opacity dim shadow blur" },

        { id: "about", group: "system", title: "About", icon: "info", file: "AboutSettings.qml",
          keywords: "version credits license help info" }
    ]
}