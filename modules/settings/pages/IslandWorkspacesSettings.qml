import ".."

SettingsPage {
    SettingsCard {
        title: "Workspace dots"

        SettingsRow {
            settingId: "island-workspaces-always"
            title: "Always shown"
            description: "This many workspace dots always show."

            SettingsSlider {
                settingKey: "workspacesAlwaysShown"
                iconName: "grid_view"
                from: 1; to: 10; stepSize: 1
            }
        }

        SettingsRow {
            settingId: "island-workspaces-max"
            title: "Most shown"
            description: "Later workspaces, up to this number, only show while they hold a window or are focused."

            SettingsSlider {
                settingKey: "workspacesMax"
                iconName: "grid_view"
                from: 1; to: 10; stepSize: 1
            }
        }
    }
}