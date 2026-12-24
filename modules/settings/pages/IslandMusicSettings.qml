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
    }
}