---
name: professional-apple-ui
description: Apply when designing, building, restyling or reviewing SwiftUI screens for a macOS or iOS app, so they look polished, native and consistent — a soft, card-based style from ONE style the user picks (10 presets, custom, or the app's existing design, never chosen silently) as design tokens, 2-3 animated HTML mockups to choose from before any SwiftUI, spring and keyframe motion with real depth, and a screenshot tour looked at in light and dark before a screen counts as done. Use it for any new or changed view, sheet, toolbar, sidebar, settings pane, onboarding or empty state, when starting an Apple app's UI or picking its look, and when a screen looks unfinished, cluttered or clipped — even if the user doesn't mention design.
---

# professional-apple-ui

**Objective**: Apple apps whose UI a picky user calls polished: a soft, friendly, card-based look with depth and motion, from design tokens, on a fully native shell (sidebar, toolbar, tab bar, inspector, menus, keyboard), built one screen at a time and looked at before it counts as done. It exists because UI built broad and blind (several screens per pass, nobody looking at the result) comes out with raw enum names, buried navigation, clipped text and controls poking out of their cards.

`$KNOWLEDGE` below is `${CLAUDE_PLUGIN_ROOT}/knowledge/design-system`; `$SKILL` is `${CLAUDE_PLUGIN_ROOT}/skills/professional-apple-ui`. The scripts need Python 3 (included with Xcode's Command Line Tools).

## Style choice

**Use ONE style per project, applied through `Theme.swift` (or the project's own design files) everywhere. Never mix styles or add colors outside them. The look is the user's decision: settle it before writing any file.**

1. If the project's `AGENTS.md` declares `UI style: <id>` (or `docs/ui-style.json` exists), use it and do not ask.
2. **Already in the code.** Otherwise look for a design the app already has: a theme or token type, named colors in the asset catalog, shared styled components, brand or design docs. If there is one, use it as it is, say where you found it, and do not generate `Theme.swift` or replace it with one of the 10 styles. Suggest recording it as `UI style: existing, <path>`; write the line only if the user agrees. With that line, every mention of the tokens or `Theme.swift` below means those files.
3. **Nothing defined: ask by showing.** Mock up the app's own main screen in 2 or 3 styles that suit its subject (step 2 of the loop below), open `$SKILL/assets/style-gallery.html` for the rest (10 styles, light and dark side by side), propose the one that fits best and say why, and wait for their pick. They can also describe their own: `$SKILL/scripts/make_style.py` builds a full, AA-checked token set from a brand color. Plain system look (native controls, no theme) is also a valid answer: record `UI style: system` and skip the theme. **Stop and wait**: until the user answers, the mockups are the only files you create.
4. Once a style is chosen, save it as `docs/ui-style.json`, add `UI style: <id>` to the project's `AGENTS.md`, and generate the theme with `$SKILL/scripts/make_theme.py`. The full setup (components, appearance, localization, screenshot tour, demo seed) is in `$KNOWLEDGE/project-setup.md`.

A request to build a screen is not a style choice, and neither is a "go ahead" about something else. If the user cannot answer (a non-interactive run, a subagent), end with the mockups and the question as the result: do not choose, build the screen or record anything. If the user named a look in the request or says "you choose", that is an answer: follow it and say which style you used.

| Style | Feel | Type | Corners |
|---|---|---|---|
| `mint-studio` | Mint hero on a warm light-grey canvas; the reference style (5 pairs below AA, see its file) | Rounded | Soft |
| `sky-harbor` | Sky blue on a cool canvas: calm, utilities and planners | Rounded | Soft |
| `lavender-loft` | Lilac: dreamy, journaling and art tools | Rounded | Soft |
| `peach-bakery` | Apricot on cream: warm, food, home and hobbies | Rounded | Soft |
| `sage-garden` | Muted sage: quiet, reading and wellbeing | Serif headings | Crisp |
| `butter-sun` | Butter yellow, dark button text: cheerful | Rounded | Rounder |
| `blush-petal` | Blush pink: playful, lifestyle and gifting | Rounded | Rounder |
| `aqua-pool` | Turquoise: fresh, health, water and travel | Rounded | Soft |
| `terracotta-clay` | Clay on sand: earthy, makers and shops | Serif headings | Crisp |
| `indigo-ink` | Periwinkle, SF Pro default: focused, pro tools | Default | Crisp |

Each style's tokens and measured contrast ratios are in `$KNOWLEDGE/styles/<id>.md`. Read only the chosen one.

## The loop for every screen

One screen per pass; polish beats breadth.

1. **Design brief before code**, in the chat: who uses the screen and for what, the one primary action, the hierarchy (first, second, third), the signature moment (the one thing people will remember, drawn from what the app is about), an ASCII wireframe, and a plan for the tight spots (button rows in narrow columns, long translated labels, many items).
2. **HTML mockups, one chosen by the user.** For a new screen, make 2 or 3 alternatives that differ in layout and signature moment (and in typeface while the style is open); for a reworked one, the proposal next to the current screen. Start each from `$SKILL/scripts/mockup_kit.py starter`, save them to `docs/ui-references/mockups/<screen>-a.html`…, animated, show them in light and dark, recommend one, and get the user's pick before writing SwiftUI. Skip it only when the change keeps the screen's layout and flow (fixing wording, tokens, controls or states on an existing screen, or a standard `Form` following a pattern the app already has), and then say in the reply that it was skipped and why. For a screen that depends mostly on native structure (a toolbar, sidebar, sheet, inspector or gesture), mock up only the content area and say in the brief which parts are native and will be judged in the screenshot tour. **Draw only what SwiftUI can reproduce as drawn** (padding, margins, type, corners, borders, effects), at the platform's real sizes. Read the typography limits in `$KNOWLEDGE/visual-system.md` (weights, italics, widths, line height per face) before drawing. Details and the CSS to SwiftUI table: `$KNOWLEDGE/review-loop.md`.
3. **Build it** with native controls, the theme tokens and the shared components (`$SKILL/assets/swift/Components.swift`, `Motion.swift`), against the realistic demo seed.
4. **Look at it**: `scripts/screenshot-tour.sh <sections>` for only the sections touched, in light and dark (plus `locale` when strings changed, `ax` on iOS when layout changed). One clean run is enough. Open the PNGs and go through the review checklist below. Then run the app and watch every transition you touched, which no PNG shows.
5. **Fix and repeat** until it passes, then tell the user which screenshots you looked at and what you changed after looking.

## Must include

- Native structure first (`NavigationSplitView`, `TabView`, `NavigationStack`, `.inspector`, `Form`, `Table`/`List`, `ContentUnavailableView`, SF Symbols). Platform specifics and known pitfalls: `$KNOWLEDGE/macos.md` or `$KNOWLEDGE/ios.md`; read the one for your platform before building.
- Navigation that shows the map (sidebar or tabs); push only to drill down; sheets only for short modal tasks.
- One primary action per screen, visually distinct and with a shortcut; destructive actions confirm and name what will be lost.
- Every value from a token (`AppTheme`, `Spacing`, `Radius`): two surface levels (canvas → card, with the soft depth `.card()` brings), at most one hero card, status as a chip (tint + its own `on…` text + symbol + word), text styles with at most three sizes, in a typeface chosen for the app's subject and free to distribute (a system face, or an open-license font the app can bundle). Where each token goes and how to choose the typeface: `$KNOWLEDGE/visual-system.md`.
- Motion on every change of state, from the `Motion` tokens: springs for what is touched or moves, ease for fades and color, keyframes for the signature moment and for success or error, zoom from an item to its detail, reveals while scrolling. Each with its Reduce Motion version. Which one goes where, and Liquid Glass: `$KNOWLEDGE/motion.md`; read it before building.
- Words for a person: display names for every enum, context on numbers, one-sentence help next to its control, every string translated from day one. Rules: `$KNOWLEDGE/copy-and-localization.md`.
- Every state designed: empty (with the action that fills it), loading (determinate when measurable, cancellable), error (what happened and what to do), many items.

## Review checklist

Run it against the screenshots, in light and dark, not against the code:

- [ ] Within 3 seconds you can tell where you are, what matters most and what the primary action is.
- [ ] No raw identifiers, enum cases or developer wording.
- [ ] One primary action, visually distinct. Destructive actions confirm.
- [ ] Nothing clipped, overlapping, spilling out of its card or awkwardly truncated, at the smallest and largest supported size (iOS: also the largest text size).
- [ ] Spacing and type from the tokens; at most three type sizes.
- [ ] Light and dark both look intentional; secondary text readable on every surface.
- [ ] Empty, loading, error and many-items states handled.
- [ ] Every action reachable by keyboard (macOS: in the menu bar) or by VoiceOver with a 44 pt target (iOS).
- [ ] Watched in the running app: nothing appears, disappears or changes in a single frame; quick repeated taps reverse cleanly; Reduce Motion keeps only fades.
- [ ] It has depth and one signature moment that belongs to this app and would look odd in another.
- [ ] Status shown with a badge or symbol plus text, not by color alone.
- [ ] Next to the approved mockup, padding, margins, type, corners and borders match; only native rendering differs. The second language fits (when strings changed).

## Must never

- Build several screens in one pass, or call a screen done without having looked at its screenshots.
- Let any view overlap another or extend outside its container, by even a pixel, in any state or language.
- Put a literal color, padding, corner radius, font size, duration or curve in a view.
- Put in a mockup something the app cannot reproduce, or a font that is commercial, unlicensed or cannot be bundled.
- Loop a decorative animation, or make the user wait for one.
- Copy a name from this skill's examples or from another product into the app's UI text.

## Must never assume

- A style: it comes from the project's `AGENTS.md` / `docs/ui-style.json`, its code or the user's pick, never from what seems to fit.
- That a color pair meets contrast because both colors belong to the style: each style file lists the measured pairs, and unlisted pairs have not been checked.
- That a screen fits because it fits in English at the default size: check the second language, the smallest window or iPhone, and the largest text size.
- The deployment target, platforms (macOS, iPhone, iPad) or languages: read them from the project or ask.

## Accumulated stack knowledge

Full definition and lessons already learned: `${CLAUDE_PLUGIN_ROOT}/knowledge/AGENTS.md` and `${CLAUDE_PLUGIN_ROOT}/knowledge/patterns/` (if there are patterns, review the ones that apply before writing). Anything learned that generalizes is promoted with `/fl:promote`.
