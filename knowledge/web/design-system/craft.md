# Craft: from the subject to a page that looks designed

Part of `professional-web-design`. It applies to every theme and to custom designs, and it is the bar when the user gives no directives at all. Motion has its own file: [motion.md](motion.md).

## 1. Start from the subject

Before any markup, write four lines in the chat:

1. **Subject and audience**: what this is, for whom, and the one thing the page must get them to do.
2. **Its world**: the materials, tools, places, documents and shapes of that subject. A tide app has tables, contour lines and waterlines; a bakery has flour, paper bags and the order of the morning.
3. **The signature**: one element taken from that world that people will remember and that would look odd on any other site. It usually lives in the hero, and it moves.
4. **What stays quiet** so that the signature stands out.

If the hero would work for a competitor by changing the logo, start again. A theme gives tokens, not a design: two projects with the same theme must not look alike.

## 2. Mockups the user chooses from

For a new or reworked page, make 2 or 3 mockups before writing it in the project:

- `docs/ui-references/mockups/<page>-a.html`, `-b`, `-c`: self-contained files that open with a double click, with the CSS and `motion.js` inlined.
- **Different bets, not three colors of one layout**: they differ in the hero idea, the composition, the typography ([typography.md](typography.md)) and the signature. With a design already declared, keep its tokens and vary the rest. With none, each one can start from a theme or from a palette of its own taken from the subject.
- **Real**: the user's copy and data, or a plausible draft marked as such; never lorem ipsum, invented customers, testimonials or figures shown as real. At least the hero, two sections and the footer.
- **Alive**: hero entrance, hover, press and scroll reveals work, on desktop and at 390 px, and with reduced motion.
- **Buildable as drawn**: spacing, type, borders, corners and effects are the ones the site will ship, with fonts that are free to distribute ([typography.md](typography.md)). If an Apple app shares the design, use only what SwiftUI can also reproduce.
- Look at them yourself in a browser at both widths before showing them, with the animations finished, and fix what you see. Without a browser, go through section 6 on the code (heights of the first screen, widths, sizes as rendered) and say that nobody has looked at them yet. Then give the paths, say in a line what each one bets on, recommend one and wait.

After the pick, delete the others and record the design: `Design theme: <name>`, or for one of its own `Design theme: custom, docs/design.md`, with its tokens (color, type, spacing, depth, motion), its measured contrast pairs and its signature.

A small change that keeps the layout doesn't need mockups; say that you skipped them.

## 3. The hero

It has a few seconds to say what this is and make people want to continue. One idea, one headline, one primary action. Pick the lightest technique that does the idea justice:

| Technique | When | Cost |
| --- | --- | --- |
| Type as image: display size, a wipe or a per-line entrance | The sentence is the strong thing | None |
| CSS or SVG scene, keyframed | The signature is a shape, a line or a diagram | A few KB |
| Real product, running or recorded | The product sells itself when seen | Medium |
| Canvas or WebGL, mounted when idle | The visitor plays with it | High; measure INP |
| Film rendered with HyperFrames | Choreography, footage or detail the browser can't draw smoothly live | A video file; see [motion.md](motion.md) |

The headline and the action are HTML, never part of the video or image. The hero leaves a hint of the next section visible.

**The signature is in the first screen, whole and playing**, at 1440×900 and at 390×844: beside, behind or through the headline, and large (at least half of the area on desktop). Work out the heights, don't trust that it will fit. A headline on the left with an empty right half, or a scene that only appears after scrolling, is an unfinished hero.

## 4. Composition, type and depth

- **Fluid type with contrast of scale.** Body 16-20 px, 45-75 characters per line. Display with `clamp()` along the theme's ratio, up to 4-8 times the body in a hero, with line height 0.95-1.1, `text-wrap: balance` and tight tracking. Self-host the fonts (`woff2`, `font-display: swap`, preload only the display face).
- **Rhythm.** Consecutive sections don't repeat a layout: alternate density, width, alignment and background. Section spacing 96-160 px on desktop, 56-80 px on mobile.
- **Depth in at least two ways**, taken from the theme: tinted soft shadows (never pure black), overlapping planes, light (a gradient with a source), texture or grain at low opacity, glass over real content. Things closer cast larger shadows and move more.
- **Imagery** with one treatment (crop, grade, radius) across the site. Without photos, draw with SVG or CSS from the subject; no gray boxes and no generic stock.
- **A drawn scene is lit, not filled in.** Shapes in one flat color look like clip art. Give it a light source, gradients that follow the form, lit and shaded edges, 4 or more planes that lose contrast with distance, contact shadows, reflections or haze where they belong, and texture (`feTurbulence` or a pattern) at low opacity. If the subject can't be drawn to that level, choose a more abstract or typographic idea: a simple thing done very well beats a poor landscape.
- **Text inside an SVG shrinks with it.** Put labels in HTML over the drawing, or draw another `viewBox` for mobile; nothing below 12 px as rendered. No part of the drawing may cover a label at any width: check at 390 px, where scenes get cropped.
- **Glows and layers that stick out** are clipped by their section (`overflow: clip`), so they never widen the page.
- **Details**: styled `::selection`, focus ring, form states and 404; icons from one family; designed empty, loading and error states.
- **Mobile is its own composition**, not the desktop stacked.

## 5. What gives away a template

Take these out unless the user asked for them or the subject justifies them: a centered headline over a purple gradient; three equal cards with an icon on top; a small uppercase label above every heading; every section fading up in the same way; the same radius and shadow on everything; emoji as icons; a logo wall or statistics that nobody provided; a single accent word in italics or in a gradient; decorative numbers (01, 02, 03) on things that have no order.

## 6. Before calling it done

Look at it in a browser, at 390, 768 and 1440 px, scrolling from top to bottom:

- [ ] In 3 seconds: what it is, for whom and what to do.
- [ ] The signature is in the first screen on desktop and mobile, belongs to this subject and is the thing you'd tell someone about.
- [ ] The typography suits the subject: the headline alone, without color or images, already says what kind of place this is.
- [ ] It isn't flat: there are planes, light and scale. Nor is it noisy: one thing leads in each view.
- [ ] Nothing changes in a single frame: hover, focus, press, menus, dialogs, accordions, page changes.
- [ ] Sections arrive while scrolling, images and heavy modules load on the way, and nothing jumps.
- [ ] With reduced motion and with JavaScript off, everything can be read and used.
- [ ] No horizontal scroll, clipped text or overlaps, with the longest real strings.
- [ ] Core Web Vitals within the thresholds of `core-web-vitals`, hero included.
