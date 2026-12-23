import ".."
import "../../../components"
import "../../theme"
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "Glow"

        SettingsRow {
            settingId: "appearance-glow"
            configKey: "glow"
            title: "Moonlight glow"
            description: "The soft glows around the island, sliders and switches."
            keywords: "halo glow light shine"

            MoonToggle {
                checked: Root.Config.glow
                onToggled: value => SettingsState.set("glow", value)
            }
        }
    }

    SettingsCard {
        title: "Theme"

        SettingsRow {
            settingId: "appearance-theme-source"
            title: "Theme source"
            description: "Use one of the themes, make the colors from the wallpaper on screen, or set your own. Choosing a theme in the theme switcher goes back to Themes."
            keywords: "colors preset wallpaper custom dynamic material you"

            MoonSegmented {
                options: [
                    { value: "preset", label: "Themes" },
                    { value: "wallpaper", label: "Wallpaper" },
                    { value: "custom", label: "Custom" }
                ]
                value: ThemeService.source
                onPicked: value => ThemeService.setSource(value)
            }
        }

        SettingsLink {
            page: "appearance-custom"
            visible: ThemeService.source === "custom"
        }
        SettingsLink { page: "appearance-apps" }
        SettingsLink { page: "appearance-wallpaper" }
    }

    SettingsCard {
        title: "Switchers"

        SettingsRow {
            settingId: "appearance-preview-delay"
            title: "Preview delay"
            description: "Resting on a theme or wallpaper card this long applies it as a preview, so scrolling fast does not apply every card."
            keywords: "theme wallpaper switcher hover"

            SettingsSlider {
                settingKey: "switcherPreviewDelayMs"
                iconName: "preview"
                from: 0; to: 600; stepSize: 10; unit: "ms"
            }
        }
    }

    SettingsCard {
        title: "Text"

        SettingsRow {
            settingId: "appearance-typewriter"
            configKey: "typewriter"
            title: "Text effects"
            description: "Typing, backspace and iris effects. Off shows the final text at once."
            keywords: "typewriter animation typing"

            MoonToggle {
                checked: Root.Config.typewriter
                onToggled: value => SettingsState.set("typewriter", value)
            }
        }
    }
}