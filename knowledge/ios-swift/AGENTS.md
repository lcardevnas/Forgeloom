# iOS and macOS (Swift) — conventions and gotchas

Forgeloom's agnostic core for Apple projects. Plain Markdown: any assistant that loads `AGENTS.md` can read it.

Reading rules:
- **Skill** = informs new code while it is being written. **Subagent** = audits code that has already been written, in an isolated pass. They do not compete for the same context.
- Every entry has three parts: *Objective*, *Must include* (or *review*) and *Must never assume* (or *Must never*). The third part prevents filling gaps with a reasonable default that is not valid for the real project: **check against the project, do not assume**.
- Before applying any rule, read from the project: Swift/iOS version (`Package.swift`, `AGENTS.md`), deployment target, and whether a `.swiftlint.yml` exists.
- New, generalizable lessons go in `knowledge/ios-swift/patterns/` (one lesson per file).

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

### `swift-high-standard`
- **Objective**: Idiomatic Swift code following Apple's API Design Guidelines.
- **Must include**:
  - Naming that reads as phrases (`remove(at index:)`, not `getX()`)
  - `struct`/`enum` by default; `class` only for reference identity or real inheritance
  - `guard` for early returns
  - `if let a, let b` instead of nesting
  - Avoid `!`/`try!` outside tests
- **Must never assume**:
  - That the project uses SwiftLint without checking whether a `.swiftlint.yml` exists
  - The Swift/iOS version without reading it from `Package.swift`/`AGENTS.md`

### `swift6-concurrency`
- **Objective**: Code that compiles in strict concurrency mode with no isolation warnings.
- **Must include**:
  - Explicit `Sendable` on anything that crosses concurrency boundaries
  - Never `@unchecked Sendable` without a comment justifying why it is safe
  - `@MainActor` on anything that touches UI
  - Explicit cancellation in long-running `Task`s
- **Must never assume**:
  - That the project is already in strict mode — check the Swift target first
  - That a non-`Sendable` type can become `Sendable` without checking whether it is truly thread-safe

### `modern-swiftui`
- **Objective**: Views written with the current API, not iOS 13-14 patterns.
- **Must include**:
  - `@Observable` (Observation) instead of `ObservableObject`/`@Published`, unless the project already uses that pattern
  - Break `body` into subviews when it exceeds ~30-40 lines
  - `.spring()` for direct user interactions and movement, `.easeInOut` for fades and color, `keyframeAnimator` for a short sequence after an event; no state change without a transition, and always a Reduce Motion version (`professional-apple-ui` has the tokens)
  - Accessibility built in as you write (`accessibilityLabel`/`accessibilityHint`, Dynamic Type respected)
- **Must never assume**:
  - That `@Observable` is available without checking the deployment target (requires iOS 17+)
  - A visual style without checking whether the project already has its own design system; if none is defined, the user picks it before any screen is written (see `professional-apple-ui`)

### `professional-apple-ui`
- **Objective**: Polished, native, consistent Apple UI: a soft card-based look from ONE of 10 styles (or a custom one) as design tokens, with depth and motion, 2-3 animated HTML mockups to choose from before SwiftUI, and a screenshot tour looked at in light and dark before a screen counts as done. Details in `design-system/` (setup, visual system, motion, macOS, iOS, copy and localization, review loop, one file per style).
- **Must include**:
  - The style recorded once per project (`UI style: <id>` in `AGENTS.md`, tokens in `docs/ui-style.json`, `Theme.swift` generated from them); every color, spacing, radius and font size from those tokens
  - Per screen: a design brief (primary action, hierarchy, signature moment, ASCII wireframe), HTML mockups the user chooses from for a new or reworked screen (2-3 alternatives for a new one), then the screenshot tour for the touched sections in light and dark, reviewed against the checklist
  - Native structure (`NavigationSplitView`/`TabView`, `.inspector`, `Form`, `Table`/`List`, `ContentUnavailableView`, SF Symbols), one primary action per screen, confirmed destructive actions
  - Status as a chip (tint + its own text color + symbol + word), display names for every enum, every string translated
  - Motion on every change of state, from the `Motion` tokens: springs for what is touched or moves, ease for fades and color, keyframes for the signature moment, success and error, reveals while scrolling; each with a Reduce Motion version (`design-system/motion.md`)
  - A typeface chosen for the app's subject and compared in the mockups (SF Pro, Rounded, New York, widths, or a bundled open-license font that scales with Dynamic Type)
  - Mockups the app can reproduce as drawn: padding, margins, type, corners, borders and effects that exist in SwiftUI, at the platform's real sizes and inside its typography limits (weights, italics, widths and line height of each face, in `design-system/visual-system.md`), compared with the built screen (table in `design-system/review-loop.md`)
  - Soft depth from the shared components, and one signature moment drawn from what the app is about
  - Empty, loading, error and many-items states for every screen
- **Must never**:
  - Build several screens in one pass, or call a screen done without looking at its screenshots
  - Let a view overlap another or extend outside its container, in any state or language
  - Loop a decorative animation, or make the user wait for one
  - Use a font that is not free to distribute, or bundle or host Apple's system font files
- **Must never assume**:
  - A style: it comes from the project's `AGENTS.md`/`docs/ui-style.json`, its existing design in code (used as it is, `UI style: existing, <path>`) or the user's pick. **If nothing is defined, ask by showing**: mockups of the app's own main screen in 2-3 styles, plus the other styles, a custom one or the plain system look (`UI style: system`). Those mockups are the only files until the user picks; if they cannot answer, end with the mockups and the question
  - That a color pair passes contrast unless the style's file lists it as measured
  - That a screen fits because it fits in English at the default size (check the second language, the smallest window or iPhone, the largest text size)

### `app-icon`
- **Objective**: App icons built from layers that every target platform can render.
- **Must include**:
  - iOS, iPadOS, macOS: an Icon Composer `.icon` (1024×1024) with Default (light), Dark and Mono (tinted and clear) checked
  - watchOS: an Icon Composer `.icon` (1088×1088), single appearance
  - tvOS: a layered image stack in the asset catalog (2-5 layers, 800×480), single appearance; Icon Composer does not build it
- **Must never assume**:
  - A design: use the project's brand or icon, or ask
  - That a flat PNG or only the light version is enough, or that watchOS and tvOS have dark or tinted variants

### `swift-testing`
- **Objective**: Tests that use Swift Testing as the default framework.
- **Must include**:
  - `@Test`/`#expect`/`#require` in projects on Xcode 16+
  - XCTest only if the project already uses it extensively or for UI testing
  - `@Test(arguments:)` instead of manual loops
  - Descriptive names that state the intent
- **Must never assume**:
  - That it can be freely mixed with XCTest in the same target without checking that the setup supports it

### `swiftdata-persistence`
- **Objective**: Correct data modeling and safe migrations.
- **Must include**:
  - `@Relationship` with delete rules (`.cascade`/`.nullify`) declared on purpose
  - A versioned `SchemaMigrationPlan` as soon as the model changes with real user data in production
- **Must never assume**:
  - That CloudKit sync is enabled without checking
  - That you must migrate from Core Data to SwiftData if the project already uses Core Data and no migration was requested

### `networking-async-await`
- **Objective**: A modern networking layer with no completion handlers.
- **Must include**:
  - `URLSession` with `data(for:)` + `async`/`await`
  - Explicit `Codable`/`CodingKeys` when the JSON does not map 1:1 to the model
  - Typed errors per layer (network / decoding / domain)
- **Must never assume**:
  - An API contract without checking `acme-contracts/openapi.yaml` (the contracts repo) if the project has one — the Swift model reflects the real contract; fields are not invented

### `privacy-manifest`
- **Objective**: `PrivacyInfo.xcprivacy` compliance for the App Store.
- **Must include**:
  - Declare "required reason APIs" (UserDefaults, file timestamps, disk space, etc.) as soon as the code uses them
  - Review the manifest of every new SPM dependency that also uses them
- **Must never assume**:
  - That a small app is exempt — the requirement is per API used, not per app size

## Subagents

### `security-review-owasp-mobile`
- **Objective**: Audit against the OWASP Mobile Top 10 (2024).
- **Must explicitly review**:
  - M1 hardcoded credentials / credentials outside Keychain
  - M2 dependencies without pinning
  - M3 tokens without expiry, biometrics without a secure fallback
  - M4 server data used without validation
  - M5 HTTP without TLS or ATS disabled without justification
  - M6 personal data logged or sent to analytics without need
  - M7 insufficient binary protections: secrets, critical logic or models shipped in the binary without protection; local license/payment/security checks not enforced by the backend; no integrity or tamper detection where the app's popularity or value justifies it
  - M8 security misconfiguration: debugging features or verbose logging left on in release builds; insecure defaults or default credentials; permissions, entitlements and data-protection classes broader than needed; app surface exposed unnecessarily (URL schemes, universal links, app extensions, file sharing)
  - M9 sensitive data in `UserDefaults` instead of Keychain
  - M10 obsolete cryptography or hardcoded keys
- **Must never**:
  - Give a generic pass without listing each finding with file:line and severity

### `accessibility-review-ios`
- **Objective**: Audit accessibility against Apple's guidelines / WCAG 2.1 AA as applicable to native apps.
- **Must explicitly review**:
  - `accessibilityLabel` describes the action, not the visual type
  - Contrast 4.5:1 (normal text) / 3:1 (large text) against the real color tokens
  - Dynamic Type without truncation or broken layout up to large sizes
  - Logical VoiceOver order, grouping where appropriate
  - Touch targets ≥44×44pt
  - Reduce Motion: every animation that travels, zooms or bounces falls back to a fade; no decorative loops
- **Must never**:
  - Mark a flow as accessible without describing the walkthrough with VoiceOver on

### `memory-review-ios`
- **Objective**: Detect retain cycles and memory leaks.
- **Must explicitly review**:
  - Closures with strong `self` in long-lived `Timer`/`NotificationCenter`/`Combine` (must use `[weak self]` unless explicitly justified)
  - Delegates as `weak var` where appropriate
  - Long-running `Task`s not cancelled in `deinit`
- **Must never**:
  - Mechanically add `[weak self]` to every closure without assessing whether there is a real cycle risk

### `performance-review-ios`
- **Objective**: Detect expensive work in the wrong place and rendering problems.
- **Must explicitly review**:
  - Heavy network/disk/compute work runs off `@MainActor`
  - Stable identity (`id:`) in SwiftUI lists
  - Images resized before being displayed
- **Must never**:
  - Recommend optimizations without evidence of a measured performance problem

## Cross-cutting

`dependency-scan`: before adding an SPM dependency, check for known unpatched CVEs and prefer the latest stable version instead of pinning an old one without reviewing pending security fixes. The gate is enforced by the hook in `common/hooks/` (it blocks); this rule informs the choice. **Never** add a new dependency for something trivial that 10 lines of your own code can solve without raising the alternative first.

`cross-repo-work`: when a feature needs something that lives in another repo (an endpoint the backend does not have, a field the API does not return), **stop at the repo boundary**: do not edit the other repo, do not invent the missing contract, do not mock it silently. Route it through the contracts repo (see *Related repositories* in this project's `AGENTS.md`): extend the shared spec `<contracts>/specs/<feature>.md` with a group for the other repo, and propose the `openapi.yaml` change (contract-first), each applied only after the user's OK. Then continue only with what this repo can do against the contract. The user starts the other repo's session with the spec as its prompt; sessions do not command each other. **Never** guess where the contract lives: if the project has no *Related repositories* section, ask.
