import ".."
import "../../../components"
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "App colors"

        SettingsRow {
            settingId: "appearance-apptheme-kitty"
            configKey: "appThemeKitty"
            title: "Kitty"
            description: "Adds one include line to kitty.conf and recolors every open Kitty window. Switching off removes the line."
            keywords: "terminal colors theme apps follow"

            MoonToggle {
                checked: Root.Config.appThemeKitty
                onToggled: value => SettingsState.set("appThemeKitty", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-btop"
            configKey: "appThemeBtop"
            title: "Btop"
            description: "Selects the kuumo theme in btop.conf and reloads a running btop. Switching off puts your theme back. Needs btop 1.4 or newer."
            keywords: "system monitor colors theme apps follow"

            MoonToggle {
                checked: Root.Config.appThemeBtop
                onToggled: value => SettingsState.set("appThemeBtop", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-gtk3"
            configKey: "appThemeGtk3"
            title: "Thunar and GTK3 apps"
            description: "Sets your GTK theme to one made from these colors. Switching off puts your own theme back. Needs the adw-gtk-theme package."
            keywords: "thunar files gtk colors theme apps follow"

            MoonToggle {
                checked: Root.Config.appThemeGtk3
                onToggled: value => SettingsState.set("appThemeGtk3", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-helium"
            configKey: "appThemeHelium"
            title: "Helium"
            description: "Sets the browser theme color through a policy file. If nothing changes, look at chrome://policy in Helium."
            keywords: "browser chromium colors theme apps follow"

            MoonToggle {
                checked: Root.Config.appThemeHelium
                onToggled: value => SettingsState.set("appThemeHelium", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-zen"
            configKey: "appThemeZen"
            title: "Zen"
            description: "Needs the Pywalfox program and add-on. Overwrites pywal's colors in ~/.cache/wal, so leave it off if you use pywal."
            keywords: "browser firefox pywalfox colors theme apps follow"

            MoonToggle {
                checked: Root.Config.appThemeZen
                onToggled: value => SettingsState.set("appThemeZen", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-vscode-style"
            configKey: "appThemeVscodeStyle"
            title: "VS Code window colors"
            description: "One color paints the whole window the same. Two colors keep the editor lighter than the sidebar and bars, like Thunar."
            keywords: "code editor vscode vscodium one two color style"

            MoonSegmented {
                options: [
                    { value: "one", label: "One color" },
                    { value: "two", label: "Two colors" }
                ]
                value: Root.Config.appThemeVscodeStyle
                onPicked: value => SettingsState.set("appThemeVscodeStyle", value)
            }
        }

        SettingsRow {
            settingId: "appearance-apptheme-delay"
            title: "Wait before recoloring"
            description: "The colors must stay the same this long before the apps change, so moving over wallpapers does not recolor them at every step."
            keywords: "apps delay theme follow debounce"

            SettingsSlider {
                settingKey: "appThemeDelayMs"
                iconName: "timer"
                from: 100; to: 3000; stepSize: 100; unit: "ms"
            }
        }
    }
}