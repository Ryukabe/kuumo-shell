import ".."
import "../../../components"
import "../../.." as Root

// The Island page.
SettingsPage {
    SettingsCard {
        title: "Glow"

        SettingsRow {
            settingId: "halo"
            configKey: "islandHalo"
            title: "Moonlight halo"
            description: "A soft glow behind the island."

            MoonToggle {
                checked: Root.Config.islandHalo
                onToggled: value => SettingsState.set("islandHalo", value)
            }
        }
    }

    SettingsCard {
        title: "Hover"

        SettingsRow {
            settingId: "island-hover-open"
            title: "Open delay"
            description: "How long to rest on the island before the extended panel opens."

            SettingsSlider {
                settingKey: "islandHoverOpenMs"
                from: 0; to: 1000; stepSize: 10; unit: "ms"
            }
        }

        SettingsRow {
            settingId: "island-hover-close"
            title: "Close delay"
            description: "How long the panel stays open after the pointer leaves. Longer is more forgiving."

            SettingsSlider {
                settingKey: "islandHoverCloseMs"
                from: 0; to: 2000; stepSize: 50; unit: "ms"
            }
        }
    }

    SettingsCard {
        title: "Keyboard"

        SettingsRow {
            settingId: "island-keyboard"
            configKey: "panelsTakeKeyboard"
            title: "Take the keyboard while a panel is open"
            description: "Lets Esc close a panel. Off means Esc only works after you click the island."

            MoonToggle {
                checked: Root.Config.panelsTakeKeyboard
                onToggled: value => SettingsState.set("panelsTakeKeyboard", value)
            }
        }
    }

    SettingsCard {
        title: "More"

        SettingsLink { page: "island-workspaces" }
        SettingsLink { page: "island-music" }
    }
}