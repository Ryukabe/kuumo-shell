# Kuumo Motion Design Specification

**Status:** Initial implementation pass applied; runtime validation still required.  
**Scope:** Quickshell shell UI and shared QML motion behavior.  
**Reference material:** `recording.mkv` (current Kuumo capture) and `recording(1).mkv` (reference capture supplied in this conversation).

## 1. Motion direction

Kuumo should feel fluid, deliberate, and physically coherent. The interface should appear to grow out of the top-center island rather than behave like unrelated windows. Motion is restrained: no decorative overshoot on every element, no unnecessary bounce, and no simultaneous animation that competes for attention.

The visual reference demonstrates a compact top-center pill, a set of expanded island states, floating dark panels, a horizontal wallpaper/theme selection surface, and a vertically arranged quick-settings surface. The consistent design cue is a common top-center origin and rounded dark surfaces. The supplied footage is visual evidence; it does not reveal the original creator's source code or exact timing values.

## 2. Motion principles

1. **One source of truth:** island geometry remains driven by the existing `Spring` component and `styles/Motion.qml` presets.
2. **Container first, content second:** the island begins its morph before the content becomes fully visible.
3. **Shared reveal envelope:** content uses the island's reveal progress, with a smoothstep curve to soften the beginning and end.
4. **Small spatial movement:** content enters with a subtle upward settle and a very small scale change. This is a supporting cue, not a separate large animation.
5. **Asymmetric timing:** entering can be slightly more deliberate; leaving should clear promptly without feeling abrupt.
6. **Respect reduced motion:** existing `Motion.ms()` and `Spring.animated` behavior remains the authority for reduced-motion settings.
7. **Keep interaction responsive:** views should not accept input until their reveal is sufficiently complete, preserving existing enable thresholds.

## 3. Shared motion tokens

The following values are the initial Kuumo tuning baseline, not measurements extracted from the reference video.

| Token | Initial value | Use |
|---|---:|---|
| Island morph response | Existing `0.46 s / speed` | Island width, height, clock position and scale |
| Island morph damping | Existing bounce-controlled value | Controls overshoot |
| Reveal start | `0.50` | Content begins appearing after half of the measured growth |
| Reveal end | `0.85` | Content reaches full reveal before the container finishes settling |
| Content offset | `7 px` | Subtle upward entrance |
| Content scale | `0.985 → 1.0` | Tiny scale settle |
| Content enter | `250 ms / speed` | Settings conditional rows and related reveals |
| Content exit | `135 ms / speed` | Faster dismissal |
| Page transition | `230 ms / speed` | Control-center page changes |
| Page scale | `0.99 → 1.0` | Small page transition settle |

The existing island spring, clock spring, workspace spring, OSD spring, switcher card spring, and button press animations are retained rather than replaced wholesale.

## 4. Component choreography

### Island morph

- Preserve the current shared `Follow` spring for width, height, clock position, and clock scale.
- Keep the clock's no-overshoot content spring separate from the island edge's morph spring.
- Continue to use the current reveal thresholds so content does not appear before the panel has room for it.
- Use smoothstep on the reveal fraction to avoid a linear-feeling opacity ramp.

### Island content

The control center, launcher, clipboard, power menu, polkit prompt, theme switcher, wallpaper switcher, media area, OSD, toast, and workspace dots now share a restrained reveal scale and vertical offset. The reveal remains driven by the existing `reveal` property, so no new independent animation clock is introduced.

### Control-center pages

- Keep the existing directional slide.
- Add a subtle scale settle.
- Use a slightly more deliberate entrance and a faster exit.

### Conditional settings rows

- Continue animating height and opacity.
- Add a small vertical offset that animates with the same enter/exit timing.
- Keep clipping enabled so the row does not draw outside its expanding container.

### Hover and press feedback

Keep hover feedback short and quiet. Press feedback should remain a quick scale response. Avoid adding spring bounce to small controls where it would make the UI feel noisy.

## 5. Performance and implementation constraints

- Do not add per-frame JavaScript animation loops to UI components.
- Prefer QML `Behavior`, `NumberAnimation`, and the existing spring component for ordinary transitions.
- Keep expensive blur and shadow effects limited to existing panel surfaces; do not multiply full-screen blur layers.
- Avoid animating layout-affecting properties on large repeated delegates when opacity/transform can provide the same result.
- Test at the user's actual display refresh rate and with the normal wallpaper/compositor load.
- Verify reduced-motion mode, rapid repeated toggles, and interrupted transitions.

## 6. Validation checklist

- [ ] Run `quickshell` and check QML load errors.
- [ ] Open and close each island mode repeatedly.
- [ ] Switch control-center pages quickly in both directions.
- [ ] Open/close launcher and clipboard while typing and while results update.
- [ ] Trigger OSD and toast while the island is expanded.
- [ ] Switch themes and wallpapers; confirm card selection behavior is unchanged.
- [ ] Test settings rows that expand/collapse.
- [ ] Test rapid interruption (open → close → open) without jumps.
- [ ] Test reduced-motion mode.
- [ ] Check CPU/GPU frame pacing on the target compositor.

## 7. Changes in this pass

- Added shared content reveal and page transition tokens to `styles/Motion.qml`.
- Changed island reveal progress to smoothstep while preserving its existing start/end thresholds.
- Applied a small shared scale/vertical reveal treatment to the main island content views.
- Refined `PageFrame` transitions with a subtle scale settle and faster exit.
- Refined `SettingsReveal` with animated vertical offset and asymmetric enter/exit timing.

## 8. Not changed

- No redesign of the visual theme, colors, typography, panel dimensions, or layout geometry.
- No replacement of the existing custom spring integrator.
- No changes to service logic, IPC, Hyprland rules, or keybindings.
- No claim that the reference creator uses the same implementation techniques or numeric values.
