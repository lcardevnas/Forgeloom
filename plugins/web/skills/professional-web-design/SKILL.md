---
name: professional-web-design
description: Use before writing or restyling any web page, landing page, component or CSS, even a small one and even if the user does not mention design, so it has design-studio polish rather than a generic template look: modular type scale, spacing in multiples of a base unit, AA contrast, prefers-reduced-motion, and ONE design applied consistently: the project's own, or one the user picks (4 themes offered, never chosen silently).
---

# professional-web-design

**Objective**: sites with a design-studio level of polish, not a generic template.

## Must include (general rules for any theme)

- Modular type scale (ratio 1.25 or 1.333, never loose sizes with no relationship)
- Spacing in multiples of a base unit (4px or 8px)
- AA contrast as a minimum, even in dark themes
- `prefers-reduced-motion` respected

## Must never

- Invent a new palette per page within the same site
- Use more than 2 type families without an explicit request

## Theme choice

**The look is the user's decision. Settle it before writing any markup or CSS, apply ONE design across the whole site and never mix themes.**

1. **Declared.** If the project's `AGENTS.md` has a `Design theme: <name>` line, use it and do not ask. A copy of the 4-theme table (it comes with Forgeloom's `AGENTS.md`) is a catalog, not a declaration.
2. **Already in the code.** Otherwise look for a design the project already has: CSS custom properties, a Tailwind or theme config, a component library's theme, brand or design docs. If there is one, use it as it is, say where you found it, and do not replace it with one of the 4 themes. Suggest recording it as `Design theme: custom, <path>`; write the line only if the user agrees.
3. **Nothing defined: ask.** Offer the 4 themes (mark the one you recommend and why), the user's own design (brand colors, fonts or a reference) and a plain unstyled page. Then **stop and wait**: create and change no file until the user answers.
4. **Record** what the user chose in `AGENTS.md`: `Design theme: <name>`, `Design theme: custom, <path>` for their own, or `Design theme: none` for unstyled, so later sessions and `design-system-compliance` respect it.

A request to build a page is not a theme choice, and neither is a "go ahead" about something else. If the user cannot answer (a non-interactive run, a subagent), end with the question as the result: do not choose, build or record anything. If the user named a look in the request or says "you choose", that is an answer: follow it and say which design you used.

The exact values of each theme are in the table and, in more detail (CSS tokens, measured contrast ratios, gaps), in `${CLAUDE_PLUGIN_ROOT}/knowledge/design-system/themes/<theme>.md`. Read only the file of the chosen theme.

| Theme | Palette | Typography | Motion | Fits |
|---|---|---|---|---|
| **1. Minimalist editorial** (`minimalist-editorial.md`) | Background `#FAFAF8`, text `#1A1A1A`, terracotta accent `#B25A2A` (adjusted from `#C1622D` to reach AA) | Serif display (Fraunces/Playfair Display) + sans body (Inter) | Subtle fade + slide, `ease-out`, 200-300ms, no bounce | Blogs, personal brand focused on reading — SwiftYourself.com |
| **2. Dark tech / modern SaaS** (`dark-tech-saas.md`) | Background `#0B0F19`, text `#E5E7EB`, violet→cyan accent gradient (`#7C3AED`→`#06B6D4`); violet as text: `#A78BFA` | Geometric display (Space Grotesk) + sans body (Inter) | Spring micro-interactions, subtle glow on hover, glassmorphism on cards | SaaS product, app landing page, developer tools |
| **3. Warm artisanal / boutique** (`warm-artisanal.md`) | Cream background `#F5EFE6`, deep green `#2F4739` (also the text color), mustard accent `#DAA644` (`#8D651C` as text on cream; adjusted from `#D9A441` to reach AA) | Humanist serif (Lora) + sans body (Work Sans) | Soft parallax, diffuse shadows, generous `border-radius` | Warm brand, artisanal/lifestyle product — Etsy shop |
| **4. Corporate trust / fintech** (`corporate-fintech.md`) | Background `#0F1B33` (dark variant) or `#FFFFFF` (light variant), blue accent `#2563EB` (`#60A5FA` as text on the dark variant), success green `#16A34A` (`#15803D` on the light variant) | Inter across the whole hierarchy (400/600/700), figures with `tabular-nums` | Fast and precise, 150ms `ease`, no bounce | Fintech, trading, financial content — Perfil Inversor |

Each theme file also defines what the original table left open (text and surface colors, state colors, type scale ratio, spacing base unit, effect parameters), with the source of every value tagged. Anything still not covered is decided once per project and documented in its `AGENTS.md`, not improvised page by page.

## Must never assume

- A theme: it comes from the project's `AGENTS.md`, its code or the user's answer, never from what seems to fit
- That one of the 4 themes has to be used: the project's own design is always valid
- A variant (for example light or dark in corporate fintech): if the declaration does not say which and the code does not show it, ask that too before writing
- That a color pair meets AA contrast just because both colors belong to the theme: each theme file lists the pairs that were measured (all pass 4.5:1), and pairs that are not listed have not been checked (for example, text over the dark theme's full gradient cannot pass)

## Accumulated stack knowledge

Full definition and lessons already learned: `${CLAUDE_PLUGIN_ROOT}/knowledge/AGENTS.md` and `${CLAUDE_PLUGIN_ROOT}/knowledge/patterns/` (if there are patterns, review the ones that apply before writing). Anything learned that generalizes is promoted with `/fl:promote`.
