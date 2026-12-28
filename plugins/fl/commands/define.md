---
description: Turns a definition into a written artifact. New project (no AGENTS.md) → charter (AGENTS.md + decisions/0001-foundation.md). Existing project (AGENTS.md present) → specs/<feature>.md, one per feature when the definition covers several, or a shared spec in the contracts repo when a feature needs more than one repo. Settles the open questions and the acceptance criteria with the user, with a recommendation for each.
argument-hint: "[project or feature name | path to a definition file]"
disable-model-invocation: true
---

# /fl:define

You turn a definition (spoken in the chat, or written in a file) into an artifact that outlives the session. There are two distinct cases and they are NOT mixed: *foundation* decisions (stack, hosting, architecture) are permanent context and do not belong inside a feature spec; work on an existing project produces only specs, one per feature.

Argument received: `$ARGUMENTS` (may be empty). If it is the path of an existing file, that file is the definition: read it whole before asking anything, and do not edit it. Otherwise it is a name or a short description, and the definition is what the user has said in the chat.

## Step 0 — Detect the case

1. Go to the repo root (`git rev-parse --show-toplevel`; if it is not a git repo, the current directory).
2. Check whether `AGENTS.md` exists at that root.
   - **It does not exist** → case **0.1, charter** (project from scratch). If the repo already has code, suggest `/fl:init` first: it records the stack from the real code and adds the Working rules, and then `/fl:define` takes the feature path.
   - **It exists** → case **0.2, spec** (one or more features on an existing project). Read it in full before continuing: the stack and architecture are already decided there and are not decided again.
3. Tell the user in one line which case you detected and why. If the user had said explicitly in the chat the opposite (e.g. "this is a new feature" with no AGENTS.md), follow what the user says and point out the inconsistency.

## Step 1 — Define

Talk it through to close whatever is missing. Ask concrete questions, a few at a time, and do not treat anything as decided that the user has not said. If this was already discussed earlier in the conversation, or the definition file says it, do not repeat it: use it.

**Every question carries your recommendation**: the option you would take and why, in one line, grounded in the code, `AGENTS.md` or the definition, plus the real alternatives. If nothing supports a recommendation (a price, a legal limit, a date), say so and just ask. A recommendation is a proposal: it becomes a decision only when the user accepts it ("go with your recommendations" accepts the ones you have shown, not later ones). What they prefer to leave open stays an open question.

- Case **0.2**: ground the questions in the real code (read `AGENTS.md`, the architecture and the files the feature touches). That is the advantage of defining here rather than in a separate chat. If the foundation sections of `AGENTS.md` carry `Open question:` lines (left by `/fl:init`), tell the user which ones this feature depends on and settle them first, updating that section only after their OK. Also settle **which repos the feature needs work in** (this one only, or also the backend, the app, ...). If `AGENTS.md` has a *Related repositories* section, it tells you where the contracts repo and the sibling repos are.
- Case **0.1**: there is no code to read; focus on technical stack, hosting/infrastructure, general architecture and planned commands (build, test, lint). Ask whether the project spans several repos (one per stack plus a contracts repo); if so, ask for the folder names, because a session in one repo has to know where the contracts repo is. Suggest the convention `<ProjectName><Suffix>` in PascalCase, with the suffix `AppleApp`, `AndroidApp`, `Backend`, `Website` or `Contracts` (for example `AcmeProductBackend`). If the definition also describes features, do not define them now: list them in the wrap-up.

### Case 0.2 — One spec or several

Decide this before the detailed questions. A feature gets its own spec when it delivers something useful by itself and can be implemented and checked without the others. Do not split by technical layer (model, API, UI) or by platform (that is one shared spec), and do not split what only makes sense together: if in doubt, keep it as one.

- **One feature** → say so in one line and go on with it.
- **Several** → show the split and **wait for the user's OK before writing any file**:
  - a table in implementation order: spec name (kebab-case), what it delivers in one sentence, which specs it depends on, which repos it needs, and whether a spec for it already exists;
  - any part of the definition that fits in no spec, or that you would leave out. Nothing is dropped silently;
  - the questions whose answer changes the split or affects several specs, with your recommendations. Ask them here, once.

  If nobody can answer, end with this proposal and write nothing. If the definition is an all-in-one document for a product with several repos whose text must be kept word for word, point the user to `/fl:import` instead.

Then define the features **one at a time**, in that order:

1. **Open questions.** Go through what the definition leaves undecided, contradicts or does not mention but the implementation needs (failure, empty and offline states, permissions, limits), only where it applies to this feature. If its spec already exists, start from the open questions in it.
2. **Acceptance criteria.** Propose the checklist yourself, from what was decided: the main path and the failures that matter, each item checkable. The user corrects or approves it; do not ask them to write it from scratch.
3. **Write its spec** (Step 2) as soon as it is approved, then go on to the next feature. If the user stops halfway, the remaining features go in the wrap-up, with what was already decided for them.

## Step 2 — Write the files

Write the files when what goes in them is settled (do not just describe them). **Never overwrite a file that already exists without asking first.**

The rule that overrides everything else: **do not add anything that was not explicitly discussed. If something was left ambiguous or undecided, mark it as an "open question" instead of assuming it** (in the charter that means not inventing a hosting provider that was never discussed; in the spec, not writing an acceptance criterion the user has not approved). A proposal the user accepted counts as discussed.

### Case 0.1 — Charter

Based on everything that has been discussed, generate two Markdown files:

1. `AGENTS.md` at the root, with the sections **Technical stack**, **Hosting/infrastructure**, **General architecture** and **Planned commands** — only what was explicitly decided, nothing invented. If the project spans several repos, add **Related repositories**: the relative paths of the contracts repo and the sibling repos, as the user gave them. It must stay under 200 lines. It always ends with the **Working rules** section below, word for word: it is Forgeloom's, not something the user decided and not an open question.
2. `decisions/0001-foundation.md` as an ADR with those same stack/hosting decisions: what was chosen, which alternatives were considered if they were mentioned, and why.

If anything about stack, hosting or architecture was left undecided, mark it as an "open question" in both files instead of assuming an option.

#### Working rules section (goes in `AGENTS.md`)

```markdown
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
```

In a backend or contracts repo, the *Design* bullet is this one instead (a repo that also holds the UI keeps the one above):

```markdown
- **Design.** This repo writes no UI: no pages, screens or styles, admin panels included. That work belongs to the web or app repo and its own session. If a feature needs a UI, follow *Cross-repo work*: describe it in the shared spec under that platform's group, and do here only this repo's part: the API in a backend repo, the contract in a contracts repo. If the project has no repo for that UI, ask where it goes; never add it here.
```

### Case 0.2 — Spec

Based on everything discussed, write the spec of each feature in Markdown (use `$ARGUMENTS` as the name if it is a feature name and there is only one spec; use the approved names if there are several; otherwise propose one in kebab-case and confirm it) with this structure:

- **Objective**: what problem it solves, in one sentence.
- **Scope**: including what is explicitly out of scope.
- **Constraints**: performance, compatibility, security. If it needs another spec implemented first, say so here: `Depends on: specs/<other-feature>.md`.
- **Acceptance criteria**: a verifiable checklist (`- [ ]`), every item checkable with a test or a concrete check. Items are ticked as they are met; a group with every box ticked is done.
- **Relevant prior decisions**: a link to the ADR in `decisions/` if there is one.

Each spec must be readable on its own: a decision that affects several specs is written in each one it affects.

Take the stack and architecture already fixed in `AGENTS.md` as given; do not repeat or change them.

**Where it goes depends on how many repos the feature needs:**

- **One repo** → `specs/<feature-name>.md` in this repo.
- **More than one repo** (for example the app needs an endpoint the backend does not have yet) → **one shared spec** at `<contracts repo>/specs/<feature-name>.md`, found through *Related repositories* in `AGENTS.md` (ask the user if that section is missing). It has the same sections, but **Acceptance criteria** is grouped under one `### <Platform>` heading per repo involved (`### iOS`, `### Backend`, ...): each group holds only what that repo must satisfy, checkable with that repo's own tests, so each repo's session can work from its group alone. This is also how another platform learns it has work: the spec is the handoff, so create it, or add the group to the existing one, before continuing. If the contracts repo is outside the working directory and writing there is denied, tell the user to restart with `claude --add-dir <that folder>`; do not write the spec anywhere else.

**Contract change.** If the feature needs new or changed endpoints or payloads, propose the change to `<contracts repo>/openapi.yaml` (contract-first: the contract is updated **before** the endpoint exists). Show the proposed diff and apply it only after the user's OK. Never make an incompatible change to a published contract without a new version (`/v2/`). What was not decided (a field type, an error code) goes in as `x-open-question`, not as a guess.

## Step 3 — Wrap up

Keep it short: no re-description of what was written.

1. List the **open questions** you marked for the user: it is the first thing they need to review.
2. State which files you created and where.
3. Case 0.1: remind them that the next step is the first feature with `/fl:define` (there will already be an `AGENTS.md`, so it will be case 0.2). If the definition already described features, list them and say to run `/fl:define` again with the same definition. If `CLAUDE.md` does not exist, suggest `ln -s AGENTS.md CLAUDE.md` so Claude Code reads the same content; do not create it yourself.
4. Case 0.2: the next step is "implement according to `specs/<feature>.md`", with plan mode first. Tests are derived from the acceptance criteria (the `test-writer` subagent, if available, exists for that).
   - **Shared spec**: each repo is implemented in **its own session**, opened in that repo. Give the user the exact first prompt for every repo involved, for example: "Implement according to `../AcmeProductContracts/specs/<feature>.md`, Backend section only". Sessions do not command each other, and this session works only on this repo's group: do not edit the other repos. The feature is done when every platform group is complete, not when one is. If the other repo's work has to come first, say so.
   - **Several specs**: give the implementation order and start with the first; each spec gets its own plan and its own `feature/<name>` branch. List the features of the split that have no spec yet, with what was already decided for them: it is written nowhere else.
5. **Do not commit.** The files are left for the user to review.
