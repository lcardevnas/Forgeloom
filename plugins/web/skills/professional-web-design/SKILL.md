---
name: professional-web-design
description: Use before writing or restyling any web page, landing page, component or CSS, even a small one and even if the user does not mention design, so it looks made by a senior design studio and not from a template: a concept and typography drawn from the subject, 2-3 animated mockups for the user to choose from, depth, spring and keyframe motion, sections that load and arrive on scroll, a standout hero, AA contrast and prefers-reduced-motion. ONE design applied consistently: the project's own, or one the user picks, never chosen silently.
---

# professional-web-design

**Objective**: sites that look made by a studio with decades of practice, also when the user gives no design directives: drawn from the subject, with depth and motion, and fast.

`$KNOWLEDGE` below is `${CLAUDE_PLUGIN_ROOT}/knowledge/design-system`; `$SKILL` is `${CLAUDE_PLUGIN_ROOT}/skills/professional-web-design`. Read `$KNOWLEDGE/craft.md`, `$KNOWLEDGE/typography.md` and `$KNOWLEDGE/motion.md` before writing a page or a mockup.

## The loop for every page

1. **Concept**, in the chat: subject and audience, its world, the signature element, what stays quiet (`craft.md`, section 1).
2. **2 or 3 animated mockups** in `docs/ui-references/mockups/`, with different ideas and typography, not only different colors. Look at them in a browser, recommend one and **wait for the pick**. Skip it only for a change that keeps the layout, and say so.
3. **Build** the chosen one with the project's tokens and the motion kit (`$SKILL/assets/motion.css` and `motion.js`, copied into the project, unless it already has a motion library).
4. **Look at it** at 390, 768 and 1440 px, scrolling from top to bottom, and with reduced motion; go through the list in `craft.md`, section 6. Fix, repeat, and say what you looked at.

## Must include (general rules for any theme)

- Fonts chosen for the subject and the job the text does, free to distribute (open license), checked for languages, figures and weight, and compared in the mockups (`typography.md`). A theme's pair is a default; a `Fonts:` line in `AGENTS.md` overrides it
- Modular type scale (ratio 1.25 or 1.333, never loose sizes with no relationship)
- Spacing in multiples of a base unit (4px or 8px)
- AA contrast as a minimum, even in dark themes
- One signature element drawn from the subject, and a hero with a single idea, using the lightest technique that does it justice (type, CSS or SVG, the product, canvas, or a HyperFrames film)
- Depth in at least two ways: planes, light, tinted shadows, texture or scale. Never flat boxes on a flat background
- A transition on every change of state: springs for what is touched or moves, ease for color and arrivals, keyframes for sequences; from the motion tokens
- Progressive loading while scrolling: first screen complete, images lazy, sections revealed as they arrive, heavy modules imported when near; all the content in the HTML
- `prefers-reduced-motion` respected: fades stay, and travel, parallax, loops and film go

## Must never

- Invent a new palette per page within the same site
- Use a commercial, trial or unlicensed font, also in a mockup
- Use more than 2 type families without an explicit request
- Hide content waiting for a script, animate the LCP element from opacity 0, or hijack the scroll
- Use the marks of a template listed in `craft.md`, section 5, or invent customers, testimonials or figures
- Install HyperFrames, FFmpeg or an animation library without the user's OK. Do suggest them when a film hero would lift the page: what it adds, why FFmpeg is needed, what it takes and what you'd do without it (`motion.md`)

## Theme choice

**The look is the user's decision. Settle it before writing any page in the project, apply ONE design across the whole site and never mix themes.**

1. **Declared.** If the project's `AGENTS.md` has a `Design theme: <name>` line, use it and do not ask. A copy of the 4-theme table (it comes with Forgeloom's `AGENTS.md`) is a catalog, not a declaration.
2. **Already in the code.** Otherwise look for a design the project already has: CSS custom properties, a Tailwind or theme config, a component library's theme, brand or design docs. If there is one, use it as it is, say where you found it, and do not replace it with one of the 4 themes. Suggest recording it as `Design theme: custom, <path>`; write the line only if the user agrees.
3. **Nothing defined: ask by showing.** Make 2 or 3 mockups of the real page, each with its own idea, starting from the theme that fits or from a palette taken from the subject. Recommend one, and mention the alternatives: the other themes, the user's own design (brand colors, fonts or a reference) or a plain unstyled page. Then **stop and wait**: until the user answers, the mockups are the only files you create.
4. **Record** what the user chose in `AGENTS.md`: `Design theme: <name>`, `Design theme: custom, <path>` for their own or for a mockup with its own palette (write its tokens in `docs/design.md`), or `Design theme: none` for unstyled, so later sessions and `design-system-compliance` respect it.

A request to build a page is not a theme choice, and neither is a "go ahead" about something else. If the user cannot answer (a non-interactive run, a subagent), end with the mockups and the question as the result: do not choose, build the page or record anything. If the user named a look in the request or says "you choose", that is an answer: build your recommendation to the same standard, without waiting, and say which design you used.

The exact values of each theme are in the table and, in more detail (CSS tokens, measured contrast ratios, gaps), in `${CLAUDE_PLUGIN_ROOT}/knowledge/design-system/themes/<theme>.md`. Read only the file of the chosen theme.

| Theme | Palette | Typography | Motion | Fits |
|---|---|---|---|---|
| **1. Minimalist editorial** (`minimalist-editorial.md`) | Background `#FAFAF8`, text `#1A1A1A`, terracotta accent `#B25A2A` (adjusted from `#C1622D` to reach AA) | Serif display (Fraunces/Playfair Display) + sans body (Inter) | Subtle fade + slide, `ease-out`, 200-300ms (sections 600ms), no bounce; lines that wipe in | Blogs, personal brand focused on reading — SwiftYourself.com |
| **2. Dark tech / modern SaaS** (`dark-tech-saas.md`) | Background `#0B0F19`, text `#E5E7EB`, violet→cyan accent gradient (`#7C3AED`→`#06B6D4`); violet as text: `#A78BFA` | Geometric display (Space Grotesk) + sans body (Inter) | Spring micro-interactions, light and glow, glassmorphism on cards, the product in motion | SaaS product, app landing page, developer tools |
| **3. Warm artisanal / boutique** (`warm-artisanal.md`) | Cream background `#F5EFE6`, deep green `#2F4739` (also the text color), mustard accent `#DAA644` (`#8D651C` as text on cream; adjusted from `#D9A441` to reach AA) | Humanist serif (Lora) + sans body (Work Sans) | Soft parallax in layers, diffuse shadows, generous `border-radius`, unhurried entrances | Warm brand, artisanal/lifestyle product — Etsy shop |
| **4. Corporate trust / fintech** (`corporate-fintech.md`) | Background `#0F1B33` (dark variant) or `#FFFFFF` (light variant), blue accent `#2563EB` (`#60A5FA` as text on the dark variant), success green `#16A34A` (`#15803D` on the light variant) | Inter across the whole hierarchy (400/600/700), figures with `tabular-nums` | Fast and precise, 150ms `ease` (sections 450ms), no bounce; charts that draw themselves | Fintech, trading, financial content — Perfil Inversor |

Each theme file also defines what the original table left open (text and surface colors, state colors, type scale ratio, spacing base unit, effect parameters), with the source of every value tagged. Anything still not covered is decided once per project and documented in its `AGENTS.md`, not improvised page by page.

## Must never assume

- A theme: it comes from the project's `AGENTS.md`, its code or the user's answer, never from what seems to fit
- That one of the 4 themes has to be used: the project's own design is always valid
- That a font has the characters, weights or tabular figures needed, or a license for the web, without checking
- That a theme is a finished design: it gives tokens, and the idea comes from the subject
- A variant (for example light or dark in corporate fintech): if the declaration does not say which and the code does not show it, ask that too before writing
- That a color pair meets AA contrast just because both colors belong to the theme: each theme file lists the pairs that were measured (all pass 4.5:1), and pairs that are not listed have not been checked (for example, text over the dark theme's full gradient cannot pass)

## Accumulated stack knowledge

Full definition and lessons already learned: `${CLAUDE_PLUGIN_ROOT}/knowledge/AGENTS.md` and `${CLAUDE_PLUGIN_ROOT}/knowledge/patterns/` (if there are patterns, review the ones that apply before writing). Anything learned that generalizes is promoted with `/fl:promote`.
