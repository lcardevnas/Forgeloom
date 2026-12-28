# Backend — language-agnostic principles

Forgeloom's agnostic core for backend services. Plain Markdown: any assistant that loads `AGENTS.md` can read it.

With no stack decided, what follows are agnostic principles. When a language/framework is chosen, each skill's spec is made concrete with its own details (for example, if it is Vapor on Swift, consistent with the rest of the stack).

Reading rules:
- **Skill** = informs new code while it is being written. **Subagent** = audits code that has already been written, in an isolated pass. They do not compete for the same context.
- Every entry has three parts: *Objective*, *Must include* (or *review*) and *Must never assume* (or *Must never*). The third part prevents filling gaps with a reasonable default that is not valid for the real project: **check against the project, do not assume**.
- New, generalizable lessons go in `knowledge/backend/patterns/` (one lesson per file).

## Working rules

These apply to every project, whatever the stack.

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

### `api-design-contract-first`
- **Objective**: Design the API in the contract before the handler.
- **Must include**:
  - OpenAPI/GraphQL updated in `acme-contracts/` (the contracts repo) before writing the endpoint
  - Consistent REST conventions (plural resources, `limit`/`cursor` pagination, uniform error shape `{error:{code,message}}`)
  - Explicit versioning (`/v1/`) from the first endpoint
- **Must never assume**:
  - That an already-published contract can be changed incompatibly without a new version

### `database-design`
- **Objective**: Correct schemas and safe migrations.
- **Must include**:
  - Indexes on columns used in frequent `WHERE`/`JOIN`/`ORDER BY` (verify it; do not assume the ORM creates them on its own)
  - Explicit eager loading to avoid N+1
  - Reversible migrations, without production table locks when an online alternative exists
- **Must never assume**:
  - That a destructive migration (`DROP COLUMN`) is safe without a prior deprecation step

### `auth-patterns`
- **Objective**: Correct authentication/authorization.
- **Must include**:
  - JWT with short expiry + refresh token
  - Verification of resource *ownership* on every endpoint that accesses user data (being authenticated is not enough)
  - Hashing with bcrypt/argon2
- **Must never assume**:
  - That logging tokens/passwords while debugging is harmless — never

### `observability-logging`
- **Objective**: Structured logging that does not expose sensitive data.
- **Must include**:
  - Structured JSON with level and request ID, not stray `print`
  - Never log passwords/tokens/cards/PII — ties into the existing secret-scanning hook (`common/hooks/`)
- **Must never assume**:
  - That verbose development logging is acceptable in production without being able to turn it off by level

## Subagents

### `api-security-review-owasp`
- **Objective**: Audit against the OWASP API Security Top 10 (2023).
- **Must review**:
  - API1 BOLA
  - API2 Broken Authentication
  - API3 Broken Object Property Level Authorization
  - API4 Unrestricted Resource Consumption
  - API5 Broken Function Level Authorization
  - API6 Unrestricted Access to Sensitive Business Flows
  - API7 SSRF
  - API8 Security Misconfiguration
  - API9 Improper Inventory Management
  - API10 Unsafe Consumption of APIs — with special focus on API1 (BOLA/IDOR), the most common flaw and the one an LLM most easily commits when generating an endpoint without thinking it through
- **Must never**:
  - Approve an endpoint that receives a resource ID without visibly checking that it verifies *ownership*

### `contract-compliance-checker`
- **Objective**: Verify that the endpoint matches `acme-contracts/openapi.yaml`.
- **Must review**:
  - Types, required/optional fields, status codes — exactly as in the contract
- **Must never**:
  - Treat a divergence from the contract as an "improvement" instead of a bug

## Cross-cutting

`dependency-scan`: before adding a new dependency (npm, PyPI, Go, Cargo or whichever manager the backend uses), check for known unpatched CVEs and prefer the latest stable version instead of pinning an old one without reviewing pending security fixes. The gate is enforced by the hook in `common/hooks/` (it blocks); this rule informs the choice. **Never** add a new dependency for something trivial that 10 lines of your own code can solve without raising the alternative first.

`cross-repo-work`: when a change affects other repos (a client that consumes the endpoint), update the contract in the contracts repo first (see *Related repositories* in this project's `AGENTS.md`) and add or extend the group for that client in the shared spec `<contracts>/specs/<feature>.md`, each applied only after the user's OK. An incompatible change to a published contract needs a new version. **Never** edit a client repo from a backend session: the user starts that repo's session with the spec as its prompt.
