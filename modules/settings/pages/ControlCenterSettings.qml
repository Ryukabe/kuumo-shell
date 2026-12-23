import ".."

SettingsPage {
    SettingsCard {
        title: "Sliders"

        SettingsRow {
            settingId: "control-slider-step"
            title: "Arrow key step"
            description: "How far a slider moves with the arrow keys once you have clicked it."
            keywords: "keyboard volume brightness"

            SettingsSlider {
                settingKey: "sliderStep"
                iconName: "keyboard"
                from: 0.005; to: 0.1; stepSize: 0.005; displayScale: 100; unit: "%"
            }
        }

        SettingsRow {
            settingId: "control-slider-large-step"
            title: "Large step"
            description: "Page Up, Page Down and Shift with the arrow keys."
            keywords: "keyboard page shift"

            SettingsSlider {
                settingKey: "sliderLargeStep"
                iconName: "keyboard"
                from: 0.05; to: 0.5; stepSize: 0.05; displayScale: 100; unit: "%"
            }
        }
    }

    SettingsCard {
        title: "Volume and brightness keys"

        SettingsRow {
            settingId: "control-volume-step"
            title: "Volume step"
            description: "How much one key press changes the volume."
            keywords: "keys osd"

            SettingsSlider {
                settingKey: "osdVolumeStep"
                iconName: "volume_up"
                from: 0.01; to: 0.2; stepSize: 0.01; displayScale: 100; unit: "%"
            }
        }

        SettingsRow {
            settingId: "control-volume-max"
            title: "Volume limit"
            description: "The loudest the keys and sliders go. Above 100% boosts the sound."
            keywords: "maximum boost loud osd"

            SettingsSlider {
                settingKey: "osdVolumeMax"
                iconName: "volume_up"
                from: 0.5; to: 1.5; stepSize: 0.05; displayScale: 100; unit: "%"
            }
        }

        SettingsRow {
            settingId: "control-brightness-step"
            title: "Brightness step"
            description: "How much one key press changes the brightness."
            keywords: "keys osd screen"

            SettingsSlider {
                settingKey: "osdBrightnessStep"
                iconName: "brightness_6"
                from: 1; to: 20; stepSize: 1; unit: "%"
            }
        }
    }

    SettingsCard {
        title: "More"

        SettingsLink { page: "control-nightlight" }
        SettingsLink { page: "control-kdeconnect" }
    }
}