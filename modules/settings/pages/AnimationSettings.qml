import QtQuick
import ".."
import "../../../components"
import "../../../styles"
import "../../hyprland"
import "../../.." as Root

// The Animations page: reduced motion, speed, bounce, and every switch for an animation.
SettingsPage {
    SettingsCard {
        title: "Motion"

        SettingsRow {
            settingId: "animations-reduce"
            configKey: "reduceMotion"
            title: "Reduce motion"
            description: "Turns animations off: things jump to where they are going and fades are instant."
            keywords: "animations off disable accessibility motion"

            MoonToggle {
                checked: Root.Config.reduceMotion
                onToggled: value => SettingsState.set("reduceMotion", value)
            }
        }

        SettingsRow {
            settingId: "animations-speed"
            title: "Animation speed"
            description: "How fast the island, the switchers and the fades move. Above 1x is faster, below 1x is slower."
            keywords: "motion fast slow duration smooth"

            SettingsSlider {
                settingKey: "animationSpeed"
                iconName: "speed"
                from: 0.25; to: 2; stepSize: 0.05; unit: "x"
            }
        }
    }

    SettingsCard {
        title: "Feel"

        SettingsRow {
            settingId: "animations-preset"
            title: "Motion preset"
            description: "Sets the speed and the three bounce sliders together."
            keywords: "calm balanced lively snappy style feel"
            stacked: true

            PresetCards {
                options: Motion.presets
                value: Motion.activePreset
                enabled: !Root.Config.reduceMotion
                opacity: enabled ? 1 : 0.5
                onPicked: value => {
                    const preset = Motion.presets.find(p => p.value === value)
                    for (const key in preset.set) SettingsState.set(key, preset.set[key])
                }
            }
        }
    }

    SettingsCard {
        title: "Bounce"

        SettingsRow {
            settingId: "animations-bounce"
            title: "Island bounce"
            description: "How much the island overshoots when it opens and closes. 0% settles without bounce; 50% is the original feel."
            keywords: "spring overshoot morph damping"

            SettingsSlider {
                settingKey: "islandBounce"
                iconName: "animation"
                from: 0; to: 1; stepSize: 0.05; displayScale: 100; unit: "%"
            }
        }

        SettingsRow {
            settingId: "animations-osd-bounce"
            title: "Volume and brightness bounce"
            description: "How much the bar overshoots when the level changes. 100% is the original feel."
            keywords: "osd spring overshoot volume brightness"

            SettingsSlider {
                settingKey: "osdBounce"
                iconName: "volume_up"
                from: 0; to: 1; stepSize: 0.05; displayScale: 100; unit: "%"
            }
        }

        SettingsRow {
            settingId: "animations-switcher-bounce"
            title: "Switcher card bounce"
            description: "How much a theme or wallpaper card springs when it is highlighted. 50% is the original feel."
            keywords: "theme wallpaper card spring grow overshoot"

            SettingsSlider {
                settingKey: "switcherBounce"
                iconName: "animation"
                from: 0; to: 1; stepSize: 0.05; displayScale: 100; unit: "%"
            }
        }
    }

    SettingsCard {
        title: "Clock"

        SettingsRow {
            settingId: "animations-clock-roll"
            configKey: "clockRoll"
            title: "Rolling digits"
            description: "The clock's digits roll when the time changes. Off changes them at once."
            keywords: "clock digit number flow roll time"

            MoonToggle {
                checked: Root.Config.clockRoll
                onToggled: value => SettingsState.set("clockRoll", value)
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

    SettingsCard {
        title: "Music player"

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

    SettingsCard {
        title: "KDE Connect"

        SettingsRow {
            settingId: "control-kdeconnect-waves"
            configKey: "kdeConnectWaves"
            title: "Signal waves"
            description: "Rings ripple out of the phone icon when you ping the phone, find it, send the clipboard or send files."
            keywords: "phone ping animation ripple"

            MoonToggle {
                checked: Root.Config.kdeConnectWaves
                onToggled: value => SettingsState.set("kdeConnectWaves", value)
            }
        }
    }

    SettingsCard {
        title: "Polkit prompt"

        SettingsRow {
            settingId: "animations-polkit-shake"
            configKey: "polkitShake"
            title: "Shake on wrong password"
            description: "The password field shakes after a wrong password."
            keywords: "polkit authentication error animation"

            MoonToggle {
                checked: Root.Config.polkitShake
                onToggled: value => SettingsState.set("polkitShake", value)
            }
        }
    }

    SettingsCard {
        title: "Scrolling"

        SettingsRow {
            settingId: "animations-scroll-step"
            title: "Scroll distance"
            description: "How far one notch of the mouse wheel scrolls the lists in Settings."
            keywords: "mouse wheel speed smooth"

            SettingsSlider {
                settingKey: "scrollStep"
                iconName: "swap_vert"
                from: 30; to: 240; stepSize: 10; unit: "px"
            }
        }

        SettingsRow {
            settingId: "animations-scroll-bounce"
            title: "Scroll bounce"
            description: "How far a list can be pulled past its top or bottom before it settles back. 0 turns the bounce off."
            keywords: "overscroll rubber band edge"

            SettingsSlider {
                settingKey: "scrollBounce"
                iconName: "swap_vert"
                from: 0; to: 80; stepSize: 5; unit: "px"
            }
        }
    }

    SettingsCard {
        title: "Hyprland windows"

        SettingsRow {
            settingId: "animations-hyprland"
            configKey: "hyprAnimation"
            title: "Window animations"
            description: HyprAnimationService.missingHook
                ? "Not connected yet: add the kuumo line to your Hyprland config (README, Window animations)."
                : "How windows and workspaces move. Reloads Hyprland."
            keywords: "hyprland workspace popin slide apple"
            stacked: true

            PresetCards {
                columns: 3
                options: HyprAnimationService.presets
                value: Root.Config.hyprAnimation
                onPicked: value => SettingsState.set("hyprAnimation", value)
            }
        }
    }

    Component.onCompleted: if (!SettingsIndex.scanning) HyprAnimationService.check()
}
