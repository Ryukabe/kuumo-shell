import ".."
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "Temperature"

        SettingsRow {
            settingId: "control-nightlight-warmest"
            inLauncher: false
            title: "Warmest"
            description: "The low end of the temperature slider."
            keywords: "night light kelvin orange"

            SettingsSlider {
                settingKey: "nightLightMinK"
                iconName: "thermostat"
                from: 1000; to: Root.Config.nightLightDefaultK; stepSize: 100; unit: "K"
            }
        }

        SettingsRow {
            settingId: "control-nightlight-coldest"
            inLauncher: false
            title: "Coldest"
            description: "The high end of the temperature slider."
            keywords: "night light kelvin blue"

            SettingsSlider {
                settingKey: "nightLightMaxK"
                iconName: "thermostat"
                from: Root.Config.nightLightDefaultK; to: 10000; stepSize: 100; unit: "K"
            }
        }

        SettingsRow {
            settingId: "control-nightlight-default"
            inLauncher: false
            title: "Starting temperature"
            description: "Used until you choose one."
            keywords: "night light kelvin default"

            SettingsSlider {
                settingKey: "nightLightDefaultK"
                iconName: "thermostat"
                from: Root.Config.nightLightMinK; to: Root.Config.nightLightMaxK; stepSize: 100; unit: "K"
            }
        }

        SettingsRow {
            settingId: "control-nightlight-step"
            title: "Slider step"
            description: "The temperature slider moves in steps of this."
            keywords: "night light kelvin"

            SettingsSlider {
                settingKey: "nightLightStepK"
                iconName: "thermostat"
                from: 10; to: 500; stepSize: 10; unit: "K"
            }
        }
    }

    SettingsCard {
        title: "Dimming"

        SettingsRow {
            settingId: "control-nightlight-gamma-min"
            inLauncher: false
            title: "Darkest"
            description: "The lowest the gamma slider goes."
            keywords: "night light gamma dim"

            SettingsSlider {
                settingKey: "nightLightMinGamma"
                iconName: "brightness_6"
                from: 10; to: Root.Config.nightLightMaxGamma; stepSize: 5; unit: "%"
            }
        }

        SettingsRow {
            settingId: "control-nightlight-gamma-max"
            inLauncher: false
            title: "Brightest"
            description: "The highest the gamma slider goes."
            keywords: "night light gamma"

            SettingsSlider {
                settingKey: "nightLightMaxGamma"
                iconName: "brightness_6"
                from: Root.Config.nightLightMinGamma; to: 100; stepSize: 5; unit: "%"
            }
        }
    }
}