import QtQuick
import ".."
import "../../../components"
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "Layout"

        SettingsRow {
            settingId: "windows-gaps-in"
            configKey: "hyprGapsIn"
            title: "Inner gaps"
            description: "Space between windows."

            SettingsSlider {
                settingKey: "hyprGapsIn"
                from: 0; to: 30; stepSize: 1; unit: "px"
            }
        }

        SettingsRow {
            settingId: "windows-gaps-out"
            configKey: "hyprGapsOut"
            title: "Outer gaps"
            description: "Space between windows and the screen edge."

            SettingsSlider {
                settingKey: "hyprGapsOut"
                from: 0; to: 60; stepSize: 1; unit: "px"
            }
        }

        SettingsRow {
            settingId: "windows-border-size"
            configKey: "hyprBorderSize"
            title: "Border size"
            description: "Thickness of the window border."

            SettingsSlider {
                settingKey: "hyprBorderSize"
                from: 0; to: 6; stepSize: 1; unit: "px"
            }
        }

        SettingsRow {
            settingId: "windows-rounding"
            configKey: "hyprRounding"
            title: "Corner rounding"
            description: "How round window corners are."

            SettingsSlider {
                settingKey: "hyprRounding"
                from: 0; to: 30; stepSize: 1; unit: "px"
            }
        }
    }

    SettingsCard {
        title: "Transparency and dimming"

        SettingsRow {
            settingId: "windows-active-opacity"
            configKey: "hyprActiveOpacity"
            title: "Focused window opacity"
            description: "1 is solid."

            SettingsSlider {
                settingKey: "hyprActiveOpacity"
                from: 0.5; to: 1; stepSize: 0.05; unit: ""
            }
        }

        SettingsRow {
            settingId: "windows-inactive-opacity"
            configKey: "hyprInactiveOpacity"
            title: "Other windows opacity"
            description: "1 is solid."

            SettingsSlider {
                settingKey: "hyprInactiveOpacity"
                from: 0.5; to: 1; stepSize: 0.05; unit: ""
            }
        }

        SettingsRow {
            settingId: "windows-dim-inactive"
            configKey: "hyprDimInactive"
            title: "Dim other windows"
            description: "Darkens windows that are not focused."

            MoonToggle {
                checked: Root.Config.hyprDimInactive
                onToggled: value => SettingsState.set("hyprDimInactive", value)
            }
        }

        SettingsRow {
            settingId: "windows-dim-strength"
            configKey: "hyprDimStrength"
            title: "Dim strength"
            description: "How dark they get."

            SettingsSlider {
                settingKey: "hyprDimStrength"
                from: 0; to: 1; stepSize: 0.05; unit: ""
            }
        }
    }

    SettingsCard {
        title: "Shadow"

        SettingsRow {
            settingId: "windows-enabled"
            configKey: "hyprShadow"
            title: "Window shadow"
            description: "A shadow under every window."

            MoonToggle {
                checked: Root.Config.hyprShadow
                onToggled: value => SettingsState.set("hyprShadow", value)
            }
        }

        SettingsRow {
            settingId: "windows-range"
            configKey: "hyprShadowRange"
            title: "Shadow size"
            description: "How far the shadow reaches."

            SettingsSlider {
                settingKey: "hyprShadowRange"
                from: 0; to: 60; stepSize: 1; unit: "px"
            }
        }
    }

    SettingsCard {
        title: "Blur"

        SettingsRow {
            settingId: "windows-enabled-blur"
            configKey: "hyprBlur"
            title: "Blur"
            description: "Blurs what is behind see-through surfaces."

            MoonToggle {
                checked: Root.Config.hyprBlur
                onToggled: value => SettingsState.set("hyprBlur", value)
            }
        }

        SettingsRow {
            settingId: "windows-size-blur"
            configKey: "hyprBlurSize"
            title: "Blur size"
            description: "Larger is softer."

            SettingsSlider {
                settingKey: "hyprBlurSize"
                from: 1; to: 20; stepSize: 1; unit: ""
            }
        }

        SettingsRow {
            settingId: "windows-passes-blur"
            configKey: "hyprBlurPasses"
            title: "Blur passes"
            description: "More is smoother and uses more GPU."

            SettingsSlider {
                settingKey: "hyprBlurPasses"
                from: 1; to: 5; stepSize: 1; unit: ""
            }
        }
    }
}
