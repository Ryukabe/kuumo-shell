import ".."
import "../../../components"
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "Music player"

        SettingsRow {
            settingId: "island-media-scroll"
            configKey: "mediaScrollUpIsNext"
            title: "Scroll up skips to the next track"
            description: "Off means scrolling down is the next track."

            MoonToggle {
                checked: Root.Config.mediaScrollUpIsNext
                onToggled: value => SettingsState.set("mediaScrollUpIsNext", value)
            }
        }

        SettingsRow {
            settingId: "island-media-breathe"
            configKey: "mediaDividerBreathes"
            title: "Breathing divider"
            description: "The glow on the divider slowly breathes."

            MoonToggle {
                checked: Root.Config.mediaDividerBreathes
                onToggled: value => SettingsState.set("mediaDividerBreathes", value)
            }
        }

        SettingsRow {
            settingId: "island-media-surge"
            configKey: "mediaDividerSurges"
            title: "Divider surge on track change"
            description: "The divider glow surges when the track changes."

            MoonToggle {
                checked: Root.Config.mediaDividerSurges
                onToggled: value => SettingsState.set("mediaDividerSurges", value)
            }
        }

        SettingsRow {
            settingId: "island-media-track-animation"
            configKey: "mediaTrackAnimation"
            title: "Track change animation"
            description: "The title and artist slide and the album art dips when the track changes."

            MoonToggle {
                checked: Root.Config.mediaTrackAnimation
                onToggled: value => SettingsState.set("mediaTrackAnimation", value)
            }
        }
    }
}