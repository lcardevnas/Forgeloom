# The review loop: mockups, demo data, screenshots

Part of `professional-apple-ui`. `$SKILL` is the skill's folder (see `project-setup.md`).

## Mockups

A mockup settles layout, spacing, type, corners, borders, hierarchy, wording and the signature moment while changing them is still cheap. The user chooses between mockups, not between descriptions.

- **A new screen gets 2 or 3 alternatives** (`library-a.html`, `library-b.html`…) that differ in what leads the screen, the layout and the signature moment, not only in color. Say in a line each what they bet on, recommend one, and wait.
- **A reworked screen** gets the proposal next to the current one, or alternatives if the layout is open.
- **No style chosen yet:** make the alternatives of the app's own main screen, each in a different style, so the user picks the look on their app and not on a generic dashboard. The gallery stays available for the other styles.
- After the pick, keep the chosen file as `<screen>.html` and delete the alternatives you made.

Keep approved mockups in `docs/ui-references/mockups/`; they are the reference each built screen is compared against.

```bash
python3 "$SKILL/scripts/mockup_kit.py" starter docs/ui-style.json docs/ui-references/mockups/library.html --platform macos --title "Library"
```

The starter has the style's tokens as CSS variables, the component classes (`.card`, `.hero`, `.chip.info`, `.btn.primary`, `.btn.secondary` (on the canvas and in toolbars), `.btn.ghost` (inside cards only), `.search`, `.circle.plan`, `.num`, `.t1`/`.t2`/`.t3`, `.bar`, `.row`, `.tile`), the style's own springs (`.enter` with `style="--i:1"` to stagger, `.lift` on tappable cards, `var(--move)` for your own transitions and keyframes), the platform's real text style sizes (`font:var(--title3) var(--font-head)`, one variable per text style), the spacing scale (`var(--xs)` to `var(--xxl)`), a light/dark toggle, and a frame: a 1280×800 window with a sidebar and toolbar, or a 393×852 phone with a tab bar. Build the screen inside `<!-- screen -->`. For icons, the Tabler webfont is linked; pick glyphs that match the SF Symbol you'll use.

**Everything in a mockup must be buildable in SwiftUI as drawn.** The user approves what they see, so a detail the app cannot reproduce is a broken promise. 1 CSS px is 1 pt.

| In the mockup | In SwiftUI | Don't draw |
| --- | --- | --- |
| Padding, margin and gap from the spacing variables | `Spacing.*` in `.padding`, stack `spacing` | Off-scale values, `vw`, `%` or `clamp()` sizes, negative margins |
| Text in a text style variable | `.font(.title3)` and so on | Other sizes, tuned `letter-spacing` or `line-height`, or a weight, italic or width the face lacks (limits in [visual-system.md](visual-system.md), *Type*) |
| System faces, or a bundled free font loaded from the same file the app will ship | `.fontDesign`, `.custom(_:size:relativeTo:)` | A face the app cannot bundle ([visual-system.md](visual-system.md), *Type*) |
| Corners from the radius variables | `RoundedRectangle(cornerRadius: Radius.*)` | Blob or one-off corner shapes |
| A solid border, drawn inside | `.strokeBorder` | `outline` or double borders, border images |
| `box-shadow` with offset and blur | `.shadow(radius:)`, with half the CSS blur | Spread |
| Linear, radial and conic gradients, `blur()`, SVG paths | The matching gradient, `.blur`, `Shape` | SVG filters, stacked CSS filters |
| A frosted bar, marked as native | System material or Liquid Glass | A custom `backdrop-filter` look as a feature |

If an idea needs something from the last column, find its SwiftUI version first or drop it. What will still differ (continuous corners, glass, system controls) is said when the mockup is shown, not discovered in the build. Open mockups in Safari: Chrome does not draw SF Rounded or New York from the system.

Rules for mockups:

- **Same tokens as the app.** Use only the CSS variables and the type scale; add no new colors. If a mockup needs a color the style lacks, that's a style decision to take to the user.
- **Real content.** Use real names, real numbers and the longest realistic strings, plus the translated version of the longest label. Lorem ipsum hides every truncation problem.
- **Show the hard states** as extra frames or toggles: empty, error, many items, and the narrowest column.
- **Nothing overflows,** not even by a pixel, and nothing is squashed or cut off to fit: the frame scrolls when there is more content. Check every card edge at the frame's width. A button row that doesn't fit gets its fallback now (wrap, stack or a shorter label), not in SwiftUI later.
- **It moves.** Entrances, press, hover and the signature moment work in the mockup, with a `prefers-reduced-motion` version, because the user is choosing those too.
- **Show both modes** before asking for the OK. The toggle is there for that.
- **The built screen matches it.** Only native rendering is left to the screenshot: glass and materials, the metrics of system controls, toolbar and sidebar behavior, and text sizes other than the default. Where the screen differs for one of those reasons, keep the SwiftUI and update the mockup. Any other difference (padding, margins, type, corners, borders, layout) is a bug in the SwiftUI: fix it.

## Demo seed

Screens built against one test item hide density, truncation and hierarchy problems, so the tour runs against a seed that looks like a real user's data three months in:

- several of each top-level thing (collections, projects, accounts), with realistic names of different lengths, including one long name;
- lists with 8–30 items, so scrolling and compact rows get exercised;
- every status the model has (queued, running, needs attention, failed, done) present somewhere;
- one entity in each empty, error and partially done state the screens handle;
- real images (generated shapes are fine) rather than gray boxes, because thumbnails change how a screen reads.

Extend the seed in the same change that needs it. Stand-in services, under `UI_TESTING`, answer after a short delay (about 2 s), so loading and progress states can be screenshotted.

## Running the tour

```bash
scripts/screenshot-tour.sh home library              # light and dark
scripts/screenshot-tour.sh -m light,dark,locale home # plus the second language
scripts/screenshot-tour.sh -m ax library             # iOS: largest Dynamic Type
```

- **Run only the sections you touched.** The whole tour is for changes that reach every screen, such as the theme or a shared component. A full run is slow, and slowness makes people skip the loop.
- **One clean run is enough.** If it passed and the screenshots are fine, don't rerun it "to confirm".
- **Each new screen gets a section, and each new state a step.** Name screenshots with a number and the state (`04-library-empty`, `04b-library-selection`) so they sort in tour order.
- On macOS the tour clicks only and never sends keystrokes. If the app isn't frontmost, keystrokes land in whatever app is (in one project they opened Finder windows). Reach every state by clicking an accessibility identifier, or by a launch-environment flag that opens the app in that state (`UI_TESTING_OPEN_SETTINGS=1`).
- Drive by accessibility identifiers (`library.importButton`), not by visible text, so the locale run works without a translation table.

## Reading the screenshots

Open the PNGs (`screenshots/<timestamp>/`) and look at each changed one. Don't skim; go through the review checklist of `professional-apple-ui` (in `knowledge/ios-swift/AGENTS.md` and the skill), in this order:

1. **Squint test.** In 3 seconds: where am I, what matters most, what's the primary action?
2. **Edges.** Go around every card, button row, chip group and column: nothing crosses a boundary or touches its neighbor, and nothing is clipped or cut mid-word.
3. **Words.** No raw identifiers, and correct case: Title Case on buttons, menus and window titles; sentence case everywhere else.
4. **Mockup.** Put the approved mockup next to the screenshot at the same frame size and compare padding, margins, type (face, size, weight), corners and borders block by block. No stray gray text on a tint.
5. **Dark.** The dark screenshot gets its own pass. It must look designed, not inverted, and secondary text must stay readable.
6. **Motion.** Not in the PNGs: run the app and go through [motion.md](motion.md), *Checking it*.
7. **States.** Empty, loading, error and many items: each one has a screenshot and each one looks intended.

Fix what you find and rerun only those sections. When you report back, name the screenshots you looked at and what you changed after looking. "Built and tests pass" says nothing about how a screen looks.
