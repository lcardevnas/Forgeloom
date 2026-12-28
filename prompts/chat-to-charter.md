# Closing prompt: chat → project charter (case 0.1)

Use it at the end of a definition chat about a **brand-new project**. It does not produce a feature spec: it produces the project's foundation (stack, hosting, architecture), which is permanent context. Paste it as-is, then move the two resulting files to the repo root (`AGENTS.md`) and to `decisions/0001-foundation.md`.

Inside Claude Code, `/fl:define` runs this same flow and writes the files for you.

---

Based on everything we have discussed, generate two Markdown files:

1. `AGENTS.md` with the sections Technical stack, Hosting/infrastructure, General architecture and Planned commands — only what we explicitly decided, nothing invented. If the project spans several repos, add a Related repositories section with the relative paths of the contracts repo and the sibling repos, exactly as we named them.
2. `decisions/0001-foundation.md` as an ADR with those same stack/hosting decisions: what was chosen, which alternatives were considered if we mentioned them, and why.

If anything about stack, hosting or architecture was left undecided, mark it as an "open question" in both files instead of assuming an option.

`AGENTS.md` also ends with this section, word for word (it is not something we decided and it is not an open question):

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

