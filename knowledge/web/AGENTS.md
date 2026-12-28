# Web — conventions and gotchas

Forgeloom's agnostic core for web projects. Plain Markdown: any assistant that loads `AGENTS.md` can read it.

Reading rules:
- **Skill** = informs new code while it is being written. **Subagent** = audits code that has already been written, in an isolated pass. They do not compete for the same context.
- Every entry has three parts: *Objective*, *Must include* (or *review*) and *Must never assume* (or *Must never*). The third part prevents filling gaps with a reasonable default that is not valid for the real project: **check against the project, do not assume**.
- New, generalizable lessons go in `knowledge/web/patterns/` (one lesson per file).

## Working rules

These apply to every project, whatever the stack; only *Design* has another version, for repos without UI.

- **Git flow.** Every repo uses git flow, with plain git. Right after `git init`, run `git symbolic-ref HEAD refs/heads/develop`: work starts on `develop` and the first commit is made there. `main` appears with the first release and holds released commits only, each tagged `vX.Y.Z`. After that: `feature/<name>` from `develop`, `release/X.Y.Z` for a release in flight, `hotfix/X.Y.Z` from `main` for urgent fixes; merge with `--no-ff`.
- **Commits.** English, conventional style (`feat(scope): ...`), 2 lines at most: a subject under about 72 characters and, only if it adds something the subject cannot, one line of context. **Never** add `Co-Authored-By` or any other attribution trailer, even if a tool suggests one.
- **Language.** Every `.md` file and every other document (specs, ADRs, READMEs, comments, OpenAPI descriptions) is written in English, whatever language the user chats in.
- **Cross-repo work.** If a feature needs work in another repo (an endpoint, a field or a screen on another platform), never edit that repo: create the shared spec at `<contracts>/specs/<feature>.md`, or extend the existing one, with a group for that platform, so its session finds the work there. The contracts repo comes from *Related repositories* in `AGENTS.md`; if the section is missing, ask.
- **Next steps.** When asked what is next, read the unticked `- [ ]` items in this repo's `specs/` and in this repo's group of each spec in `<contracts>/specs/`, and report them with the open questions. If the contracts repo is not reachable, say so; never guess its location.
- **Challenge decisions.** If you think the user's decision is wrong or a clearly better option exists, say so before acting: state the concern in a sentence or two, show the better way and its trade-off, and let the user decide. Raise it once; if they confirm their choice, follow it without bringing it up again. Speak up for real risks (security, data loss, rework, breaking the spec-first or contract-first flow), not for matters of taste.
- **Design.** The look of a UI (theme, colors, fonts, variant) is the user's decision. Use the design `AGENTS.md` declares (`Design theme:` or `UI style:`) or the one already in the code, as it is. If neither exists, ask by showing: make 2-3 self-contained, animated HTML mockups of the real page or screen in `docs/ui-references/mockups/`, each with a different idea drawn from the product's subject, recommend one and wait. Until they pick, write no other UI file and record nothing; if nobody can answer, end with the mockups and the question. A new or reworked page or screen in a project that already has a design also gets mockups to choose from. A request to build a page or screen is not a choice of look; "you choose" is, and then you build your recommendation. Whatever a mockup shows (spacing, type, borders, corners, effects) must be reproducible as drawn on the target platform, above all in iOS and macOS apps, and every font must be free to distribute: an open license, or the platform's own system faces. With no directives the result is still studio work: depth, one signature element, a smooth transition on every state change, and a reduced-motion version.
- **Code.** Before adding a file, abstraction, config option or dependency, state in one line the simplest version that works without it and why that is not enough; if you cannot, build the simple version. Stay inside the task: no drive-by refactors, renames or reformatting. Remove what you replace: no dead or commented-out code, unused imports or `_old` copies. No defensive code for cases the caller cannot trigger; validate at system boundaries. Comments only for the non-obvious why, never to restate the code. Scratch work goes outside the repo.
- **Tests.** Test behaviour, not lines: a few tests on the main path plus the one edge case that would really hurt (auth, money, data loss, the bug being fixed). Extend an existing test before adding a new file; do not test framework behaviour, constants or getters. Run only the tests for what you touched, unless the user or CI asks for the full suite.
- **Final summaries.** When you finish, say what changed and what needs the user's decision or review (open questions, failures, skipped steps). Go straight to the point: **never** add long explanations or re-describe features unless the user asks for them.

## Skills

### `professional-web-design`
- **Objective**: sites that look made by a studio with decades of practice, also when the user gives no design directives: drawn from the subject, with depth and motion, and fast. Details in `design-system/craft.md` (concept, mockups, hero, composition, checklist), `design-system/typography.md` (choosing fonts) and `design-system/motion.md` (motion, loading on scroll, film heroes).
- **Must include** (general rules for any theme):
  - Fonts chosen for the subject and the job the text does, free to distribute (open license), checked for languages, figures and weight, and compared in the mockups (`design-system/typography.md`). A theme's pair is a default; a `Fonts:` line in `AGENTS.md` overrides it
  - Modular type scale (ratio 1.25 or 1.333, never loose sizes with no relationship)
  - Spacing in multiples of a base unit (4px or 8px)
  - AA contrast as a minimum, even in dark themes
  - A concept before markup: subject and audience, its world, one signature element, what stays quiet
  - 2-3 animated HTML mockups to choose from for a new or reworked page (`docs/ui-references/mockups/`), with different ideas and not only different colors
  - Depth in at least two ways (planes, light, tinted shadows, texture, scale), and a hero with a single idea, using the lightest technique that does it justice: type, CSS or SVG, the product, canvas, or a film rendered with HyperFrames
  - A transition on every change of state, from the motion tokens: springs for what is touched or moves, ease for color and arrivals, keyframes for sequences
  - Progressive loading while scrolling: first screen complete, images lazy, sections revealed as they arrive, heavy modules imported when near; all the content in the HTML
  - `prefers-reduced-motion` respected: fades stay, and travel, parallax, loops and film go
- **Must never**:
  - Invent a new palette per page within the same site
  - Use more than 2 type families without an explicit request
  - Hide content waiting for a script, animate the LCP element from opacity 0, or hijack the scroll
  - Invent customers, testimonials or figures, or install HyperFrames, FFmpeg or an animation library without the user's OK (do suggest them, with the reason, when a film hero would lift the page: `design-system/motion.md`)
- **Theme choice**: the look is the user's decision. Use the `Design theme: <name>` line of the project's `AGENTS.md`; if there is none, the design already in the code (tokens, theme config, brand docs), as it is. **If nothing is defined, ask by showing**: 2-3 mockups of the real page, starting from a theme below or from a palette taken from the subject; the user's own design and a plain unstyled page are also valid answers. The mockups are the only files until the user picks; if they cannot answer, end with the mockups and the question. Record the answer as `Design theme: <name>` (or `custom, <path>`, or `none`) and **never mix themes within the same project**. The table below is a catalog, not a declaration. Each theme is detailed in `design-system/themes/<theme>.md`.
- **Must never assume**:
  - A theme: it comes from the project's `AGENTS.md`, its code or the user's answer, never from what seems to fit
  - That one of the 4 themes has to be used: the project's own design is always valid
  - That a font has the characters, weights or tabular figures needed, or a license for the web, without checking
  - That a theme is a finished design: it gives tokens, and the idea comes from the subject
  - A variant (for example light or dark in corporate fintech): if the declaration does not say which and the code does not show it, ask that too before writing

| Theme | Palette | Typography | Motion | Fits |
|---|---|---|---|---|
| **1. Minimalist editorial** (`minimalist-editorial.md`) | Background `#FAFAF8`, text `#1A1A1A`, terracotta accent `#B25A2A` (adjusted from `#C1622D` to reach AA) | Serif display (Fraunces/Playfair Display) + sans body (Inter) | Subtle fade + slide, `ease-out`, 200-300ms (sections 600ms), no bounce; lines that wipe in | Blogs, personal brand focused on reading — SwiftYourself.com |
| **2. Dark tech / modern SaaS** (`dark-tech-saas.md`) | Background `#0B0F19`, text `#E5E7EB`, violet→cyan accent gradient (`#7C3AED`→`#06B6D4`); violet as text: `#A78BFA` | Geometric display (Space Grotesk) + sans body (Inter) | Spring micro-interactions, light and glow, glassmorphism on cards, the product in motion | SaaS product, app landing page, developer tools |
| **3. Warm artisanal / boutique** (`warm-artisanal.md`) | Cream background `#F5EFE6`, deep green `#2F4739` (also the text color), mustard accent `#DAA644` (`#8D651C` as text on cream; adjusted from `#D9A441` to reach AA) | Humanist serif (Lora) + sans body (Work Sans) | Soft parallax in layers, diffuse shadows, generous `border-radius`, unhurried entrances | Warm brand, artisanal/lifestyle product — Etsy shop |
| **4. Corporate trust / fintech** (`corporate-fintech.md`) | Background `#0F1B33` (dark variant) or `#FFFFFF` (light variant), blue accent `#2563EB` (`#60A5FA` as text on the dark variant), success green `#16A34A` (`#15803D` on the light variant) | Inter across the whole hierarchy (400/600/700), figures with `tabular-nums` | Fast and precise, 150ms `ease` (sections 450ms), no bounce; charts that draw themselves | Fintech, trading, financial content — Perfil Inversor |

### `core-web-vitals`
- **Objective**: Meet Google's "good" thresholds.
- **Must include**:
  - LCP ≤2.5s (`fetchpriority="high"` on the above-the-fold image, `lazy` on the rest)
  - INP ≤200ms (no blocking JS on interaction)
  - CLS ≤0.1 (explicit `width`/`height` or `aspect-ratio` before loading)
  - Modern formats (WebP/AVIF) with fallback
  - Loading on scroll: `content-visibility: auto` with `contain-intrinsic-size` on long sections, heavy modules imported when near the viewport
  - Hero film: the poster carries the LCP and the video loads after the page; the LCP element never starts at `opacity: 0` (Chromium does not count it until it is visible)
- **Must never assume**:
  - That a third-party embed or script does not affect INP without measuring it

### `technical-seo`
- **Objective**: Technical SEO from the HTML, not added afterwards.
- **Must include**:
  - A single `<h1>`, heading hierarchy with no skipped levels
  - Per-page `title`/`meta description`/Open Graph, not site-wide generics
  - JSON-LD of the applicable type
  - Semantic HTML (`<nav>`, `<main>`, `<article>`)
- **Must never assume**:
  - Duplicating `title`/`meta description` across pages

### `web-accessibility`
- **Objective**: Accessible HTML by default, WCAG 2.2 AA.
- **Must include**:
  - ARIA only when semantic HTML is not enough (never a redundant `role` on an element with native semantics)
  - Visible focus, always
  - Touch target ≥24×24px (new criterion in 2.2)
  - `<label>` associated with every input, not only a placeholder
  - Anything that moves by itself for more than 5 seconds can be paused (2.2.2), and `prefers-reduced-motion` removes travel, parallax and loops
- **Must never assume**:
  - That a third-party component (date picker, modal) is accessible without checking it — flag it if it cannot be verified

## Subagents

### `security-review-owasp-web`
- **Objective**: Audit against the OWASP Top 10 for web (2025, current).
- **Must review / do**:
  - A01 Broken Access Control (includes SSRF)
  - A02 Security Misconfiguration
  - A03 Software Supply Chain Failures (includes vulnerable and outdated components)
  - A04 Cryptographic Failures
  - A05 Injection
  - A06 Insecure Design
  - A07 Authentication Failures
  - A08 Software or Data Integrity Failures
  - A09 Security Logging and Alerting Failures
  - A10 Mishandling of Exceptional Conditions (fail-open behavior, error messages that leak information, unhandled errors) — each one explicitly
- **Must never**:
  - Give a generic pass without going through the complete list

### `core-web-vitals-audit`
- **Objective**: Measure/estimate against the thresholds of the `core-web-vitals` skill.
- **Must review / do**:
  - Point to the concrete cause per file ("image X weighs Y, has no explicit dimensions, causes Z of CLS"), not a generic "optimize images"
- **Must never**:
  - Pass without a figure or a concrete cause

### `accessibility-audit-web`
- **Objective**: A real audit against WCAG 2.2 AA.
- **Must review / do**:
  - Go criterion by criterion through the accessibility skill, with concrete findings
- **Must never**:
  - Say "looks accessible" without going through the criteria

### `design-system-compliance`
- **Objective**: Verify use of the chosen theme.
- **Must review / do**:
  - That new code uses the declared design's tokens (color/typography/spacing/motion from the 4-theme table, or from the path in `Design theme: custom, <path>`), not loose values
  - That state changes are animated with the motion tokens: no interactive element without a transition, no `transition: all`, no animated layout properties, and a `prefers-reduced-motion` version
- **Must never**:
  - Approve a hardcoded value that should come from the theme
  - Pick a theme when the project declares none, or check a custom design against the 4 themes

## Cross-cutting

`dependency-scan`: before adding an npm dependency, check for known unpatched CVEs and prefer the latest stable version instead of pinning an old one without reviewing pending security fixes. The gate is enforced by the hook in `common/hooks/` (it blocks); this rule informs the choice. **Never** add a new dependency for something trivial that 10 lines of your own code can solve without raising the alternative first.

`cross-repo-work`: when a feature needs something that lives in another repo (an endpoint the backend does not have, a field the API does not return), **stop at the repo boundary**: do not edit the other repo, do not invent the missing contract, do not mock it silently. Route it through the contracts repo (see *Related repositories* in this project's `AGENTS.md`): extend the shared spec `<contracts>/specs/<feature>.md` with a group for the other repo, and propose the `openapi.yaml` change (contract-first), each applied only after the user's OK. Then continue only with what this repo can do against the contract. The user starts the other repo's session with the spec as its prompt; sessions do not command each other. **Never** guess where the contract lives: if the project has no *Related repositories* section, ask.
