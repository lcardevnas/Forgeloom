# Visual system

Part of `professional-apple-ui`.

Every value comes from `Theme.swift` (generated from `docs/ui-style.json`). A literal color, padding, font size or corner radius in a view is a bug. The reason is practical: light and dark, a second platform and a later restyle all happen in one file instead of in every view.

## Color tokens: where each one goes

| Token | Use | Never |
| --- | --- | --- |
| `canvas` | Window / screen background | As a card fill |
| `sidebar` | Sidebar (macOS, iPad), tab bar tint surface | |
| `card` | Cards | Nested inside another card |
| `well` | Image wells, inset areas and empty progress tracks inside a card | As a third surface tone of its own |
| `checker` | Second square of the transparency checkerboard | |
| `line` | Hairlines between compact rows inside one card | Around cards (`.card()` has its own edge) |
| `text` | Titles and body | Pure black or white instead |
| `text2` | Secondary text, meta, captions | On a tint |
| `text3` | Placeholders, decorative labels, disabled | For anything the user has to read |
| `hero` / `onHero` / `chipOnHero` | The one hero card per screen: its fill, its text, the chips inside it | On more than one card per screen |
| `accent` | Progress fills, done state, sidebar symbols | As text or as a tint for text (too light); as a large fill |
| `primary` / `onPrimary` | The primary button; also the app's `AccentColor`, which tints tab labels, links and toolbar items | On secondary buttons |
| `brandTint` / `onBrandTint` | Brand or done chips, the selected sidebar row | |
| `info` / `onInfo` | In progress, informational | |
| `plan` / `onPlan` | Planning, drafts, secondary categories | |
| `attention` / `onAttention` | Needs the user: review, warnings, missing things | |
| `danger` / `onDanger` | Failed, destructive, broken limits | Decoration |
| `cardShadow`, `cardEdge`, `heroLight` | Depth, applied by `.card()` and `.heroCard()`; derived from the style when the theme is generated | By hand in a view |
| `…Strong` (`infoStrong`…) | Solid dots, small indicators, stage bars, graph series | Text on a tint |

**Tints always pair with their own text color:** `info` with `onInfo`, and so on. Black, gray or `text2` on a tint looks dirty and fails contrast. Status is never shown by color alone either: every chip has a symbol and a word.

## Surfaces

There are two levels: the canvas, and the cards on it. An image well inside a card uses `well` (the canvas tone), never a third shade. The tone difference between canvas and card does most of the separation, and it holds in dark mode because the dark tokens keep the same order of lightness. On top of it, `.card()` and `.heroCard()` add a wide, soft shadow (and a hairline edge in dark mode), so the screen has depth instead of looking flat. Don't add borders or shadows of your own. Depth, glass and motion: [motion.md](motion.md).

## Type

**Choosing it.** The typeface is part of the look, so it is chosen for the app's subject and compared in the mockups. The style brings a default; change `font` in `docs/ui-style.json` and regenerate when the subject asks for another.

| Voice | Use | Suits |
| --- | --- | --- |
| Neutral, precise | SF Pro (`default`) | Pro tools, finance, dense data |
| Friendly, soft | SF Rounded (`rounded`) | Home, health, habits, children |
| Literary, calm | New York on headings (`serif`) | Reading, journaling, culture, crafts |
| Technical | SF Mono on codes, times and figures only (`.monospaced()`) | Developer and measurement tools |
| Sporting, compact | SF Pro with `.fontWidth(.condensed)` or `.expanded` on large numbers and titles | Fitness, timing, motorsport |
| A brand's own | A bundled free font on titles; body stays on SF | Apps with an established brand |

System faces come first: they cover every system language, adjust their optical size and weigh nothing. A bundled font needs a free license (below), a TTF or OTF file, the characters of every language shipped, the file in the target and in `UIAppFonts` (`ATSApplicationFontsPath` on macOS), and Dynamic Type through `relativeTo:`. Put it next to the theme, never in views:

```swift
extension AppTheme {
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .custom("Fraunces-SemiBold", size: size, relativeTo: style) // the PostScript name
    }
}
```

**Only fonts that are free to distribute.** Two sources, nothing else:

- **The system faces** (SF Pro, SF Rounded, SF Mono, New York), through the system APIs. Never bundle, convert or host their files: Apple licenses them for its own platforms only.
- **Open-license fonts** (SIL OFL, Apache 2.0), for example from Google Fonts. Read the license that comes with the file, keep it next to the font in the repo and ship its text in the app's acknowledgements. If it reserves the font name, ship the file unmodified.

"Free for personal use", trial and desktop-only fonts are not free to distribute, and neither are the other fonts that come with macOS. If the brand uses a commercial font, say so and propose the closest open one; don't put the commercial one in a mockup. If the license cannot be confirmed, don't use the font.

**What Apple platforms can and cannot set.** Mockups stay inside these limits, because a browser fakes what is missing:

| Face | Weights | Italic | Widths (`.fontWidth`) |
| --- | --- | --- | --- |
| SF Pro | Ultralight to Black | Yes | Compressed, condensed, standard, expanded |
| SF Rounded | Ultralight to Black | No | Standard only |
| New York | Regular to Black, nothing lighter | Yes | Standard only |
| SF Mono | Light to Heavy | Yes | Standard only |
| Bundled font | Only the files in the target, never a faked bold or italic | Only if its file is bundled | Only if the font has them |

- **Line height** is the text style's. `.lineSpacing` adds to it and never tightens it, so no display titles with lines closer than the default.
- **Letter spacing** is the font's own; the system faces adjust it by size. Use `.tracking` only on short uppercase labels, in points.
- **Not in SwiftUI `Text`**: justified text, balanced line breaks (`text-wrap`), outlined letters, drop caps, text wrapping around a shape.
- **Sizes**: on iOS every text grows with Dynamic Type, so no layout may depend on a title fitting on one line. macOS text styles are smaller than on iOS: never reuse an iPhone mockup's sizes for the Mac.

At most two families. Try the longest real title in the second language and at the largest text size.

**Using it.** Use the style's font design everywhere (`AppTheme.bodyDesign` at the root, `AppTheme.headingDesign` on titles). Build hierarchy from heavy weights, not from many sizes, and use at most three sizes per screen. Map everything onto text styles, so Dynamic Type (iOS) and accessibility sizes keep working:

| Role | Text style | iOS | macOS |
| --- | --- | --- | --- |
| Page greeting / title | `.largeTitle.bold()` | 34 | 26 |
| Section header | `.title3.bold()` | 20 | 15 |
| Card title | `.headline` | 17 | 13 |
| Stat number | `.title.bold()` with `.monospacedDigit()` | 28 | 22 |
| Body, meta | `.body` / `.subheadline` in `text2` | 17 / 15 | 13 / 11 |
| Buttons | `CapsuleButtonStyle`: semibold `.subheadline` on iOS, `.body` on macOS | 15 | 13 |
| Chips, badges | `.caption.weight(.semibold)` | 12 | 10 |

## Spacing

A 4 pt scale: `xs 4`, `s 8`, `m 12`, `l 18`, `xl 24`, `xxl 36`.
- Card padding is 22, and 26 on the hero card. The gap between cards is 18.
- The macOS detail pane has insets of 36 horizontal and 26 top. On iPhone, use the system margins (`.contentMargins` / `.scenePadding()`) plus `l` between cards.
- Within a card, `m` separates related elements and `l` separates groups.

## Shapes

- `Radius.hero` for the hero card, `Radius.card` for cards, `Radius.tile` for image wells and big thumbnails, `Radius.thumbnail` for small ones. Use `.continuous` corner style (`RoundedRectangle(cornerRadius:style: .continuous)`).
- Buttons, chips, badges and the search field are capsules. Icon-only buttons are circles.
- SF Symbols on stat cards sit in 40 pt tinted circles (`IconCircle`), using the role tint and its `on…` color, with `.symbolRenderingMode(.hierarchical)`.

## Density

Be generous but never wasteful. A screen's most important blocks fit without scrolling at its reference size (macOS 1440×900 for a dashboard, the smallest supported iPhone for the first screen). Collections of many items use compact rows inside one card, not one card per row. One card per row is right only for a few rich items.

## Dark mode

Check it on its own; it isn't the light mode inverted. The dark tokens deepen and desaturate the tints and lighten their text. Look for secondary text fading into cards, for chips that glow, and for the hero card becoming the loudest thing on screen. Thumbnails of transparent art need a neutral well (or the checkerboard) in both modes.

## Custom views

A custom view (a canvas, an image preview, a chart) still:
- opens at a sensible framing (zoom to fit, content centered), never clipped or scrolled to an arbitrary offset;
- uses the tokens: a subtle dot grid in `line` on `canvas` for a workspace, and a `well` or checkerboard for images;
- has an accessible alternative for anything mouse- or gesture-only (a list view of a node graph, for example).

## Changing the style later

Edit `docs/ui-style.json` (or regenerate it with `make_style.py`), run `check_style.py`, regenerate `Theme.swift`, and run the whole tour, because this change reaches every screen. Never hand-edit colors in `Theme.swift`.
