# Motion and depth

Part of `professional-apple-ui`. The tokens and modifiers named here are in `assets/swift/Motion.swift` and `Components.swift` (iOS 17 / macOS 14 or later). With `UI style: existing` or `system` there is no generated theme: replace `AppTheme.bounce` with `0.15`, and leave out what needs `AppTheme`.

**Rule: nothing changes on screen in a single frame.** A value, a color, a row, a sheet and a screen all move from the old state to the new one. The other half of the rule: motion explains something (where it came from, what changed, what you pressed). If you can't say what it explains, take it out.

## Which one to use

| What happens | Motion | How |
| --- | --- | --- |
| Finger or pointer down | `Motion.press`, spring | `CapsuleButtonStyle`, `.buttonStyle(.pressableCard)` |
| Status or color changes in place | `Motion.state`, ease in and out | `.animation(Motion.state, value:)`; symbols with `.contentTransition(.symbolEffect(.replace))` |
| A phrase becomes another one (a button after its action) | old out, then new in | inside a `ZStack`: `Text(phrase).id(phrase).transition(.swap)`, with `.animation(Motion.state, value: phrase)` outside. A plain cross-fade or `.interpolate` prints one phrase over the other |
| A number changes | `Motion.move`, spring | `.contentTransition(.numericText(value:))` with `.monospacedDigit()` |
| Something is added, removed, reordered or expanded | `Motion.move`, spring | `withAnimation(Motion.move)` around the state change, plus a `.transition` (`.blurReplace`, or `.move(edge:).combined(with: .opacity)`) |
| A screen opens | `Motion.enter`, staggered | `.entrance(0)`, `.entrance(1)`… on the blocks visible at launch |
| A long page scrolls | follows the scroll | `.scrollReveal()` on cards in a `LazyVStack`, never on text the user is reading |
| Something good finishes | keyframes | `.celebrate(trigger:)` on an icon or badge, never on a card (it would run over its neighbors), with `.sensoryFeedback(.success, trigger:)` |
| Input is rejected | keyframes | `.shake(trigger:)` on the field, next to the message that says why |
| Item to its detail | zoom | iOS 18: `.matchedTransitionSource(id:in:)` and `.navigationTransition(.zoom(sourceID:in:))`; inside one screen, `matchedGeometryEffect` |
| Loading to content | old out, then new in | `.redacted(reason: .placeholder)` in the final layout, then `.transition(.swap)` on both, without `.entrance()` on the block that replaces the placeholder; the layout doesn't jump |
| The app launches (iOS) | none: the first frame is already the app's | launch screen in the `canvas` color ([project-setup.md](project-setup.md)) |
| Pointer over a tappable card | `Motion.move`, spring | `.hoverLift()` (macOS, iPad) |

Springs for whatever the user touches or whatever moves; ease for fades and color; keyframes only for a short sequence with several beats, once, after an event. The bounce comes from the style (`AppTheme.bounce`: crisp corners 0, soft 0.15, rounder 0.28), so a pro tool and a gift app don't move alike.

## The signature moment

Every app gets **one** moment people remember, drawn from what the app is about: a tide line that rises to today's level, a stamp that lands when a trip closes, a chart that draws itself on opening. Put it on the hero card or on the action that matters most, propose it in the mockup, and keep the rest of the motion quiet. Build it with `keyframeAnimator`, `phaseAnimator`, `Canvas` or a `Shape` with `animatableData` before considering a dependency.

## Depth

- Cards and the hero have a soft shadow, a hairline edge in dark mode and light in the hero's corner, all from `.card()` and `.heroCard()`. The values are derived from the style; `heroLight` is always on the side that raises the text's contrast. Don't stack shadows of your own on top.
- **Liquid Glass (iOS 26, macOS 26 and later).** The system's bars, toolbars, tab bars and sheets get it for free: don't put backgrounds behind them. Use `.glassEffect()` or `.buttonStyle(.glass)` only on controls that float over content, grouped in a `GlassEffectContainer`, behind `if #available`, with `.regularMaterial` as the fallback. Never on cards or under long text.
- **A drawn scene is lit, not filled in.** Shapes in one flat color look like clip art. Give it a light source, gradients that follow the form, 3 or more planes that lose contrast with distance, and contact shadows, all from the style's tokens and their opacities. If the subject can't be drawn to that level at the size it has, lead with data or type: a curve done very well beats a poor landscape. Text and chips over a scene sit on an area kept clear for them, never half cut off by the edge.
- Depth has an order: canvas, card, floating control, sheet. Something nearer moves more and casts a larger shadow.

## Never

- A literal duration, curve or delay in a view.
- `.animation(_:)` without `value:`, which animates changes nobody asked for.
- An animation that delays the user: controls respond from the first frame, and an entrance is over in about a second.
- Loops that run while nothing is happening (they cost battery, and UI tests wait for them). A running task may show progress; decoration may not loop.
- `.entrance()` on every row of a long list, or again each time the user comes back to a tab.
- Animated blur, or shadows that change over large areas in a scrolling list. Animate opacity, offset, scale and rotation.

## Reduce Motion and Reduce Transparency

The bundled modifiers read `accessibilityReduceMotion` and keep only the fade. Anything you write does the same: replace travel, zoom, bounce and parallax with an opacity change, never with nothing. Navigation and system transitions adapt on their own. With `accessibilityReduceTransparency`, use a solid `card` instead of a material.

## Checking it

A screenshot doesn't show motion. Run the app and exercise each transition you touched, in both directions and with quick repeated taps (it must reverse, not queue up), then again with Reduce Motion on. On a simulator, record it with `xcrun simctl io booted recordVideo motion.mov` look at its frames (`ffmpeg -i motion.mov -vf "fps=20,scale=200:-1,tile=9x5" -frames:v 1 frames.png` if FFmpeg is installed) for overlapping texts, flashes and jumps, and offer the clip to the user. Say what you watched and what you could not.
