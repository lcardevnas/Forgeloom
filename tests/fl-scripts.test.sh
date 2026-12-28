#!/usr/bin/env bash
# plugins/fl/scripts: import-check.sh and source-check.sh. Each case breaks one thing in a valid fixture.
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
SCRIPTS="$ROOT/plugins/fl/scripts"
cd "$WORK" || exit 1

# ── import-check ──────────────────────────────────────────────────────────────
IC="$SCRIPTS/import-check.sh"
export FL_IMPORT_LINT_CMD=true
fixture() { # [extra or replacement rows]
  rm -rf App Api; mkdir -p App/specs Api
  printf '# Acme\n\n## Login\n- The user signs in with email.\n- Three failures lock the account.\n\nGET /me returns the profile.\n' > source.md
  printf '# Login spec\n\n- [ ] The user signs in with email.\n  - [ ] Three failures lock the account.\n### Login\n' > App/specs/login.md
  printf 'paths:\n  /me:\n    description: |\n      GET /me returns the profile.\n' > Api/openapi.yaml
  echo '# App' > App/AGENTS.md
  write_map "| R1 | 1 | Acme | - | dropped | title only |" "| R2 | 3-5 | Login | App/specs/login.md | verbatim | |" "| R3 | 7 | Login | Api/openapi.yaml | openapi | |"
}
write_map() {
  { printf '# Map\n\nsource: source.md\nsha256: %s\n\n' "$(shasum -a 256 source.md | cut -d' ' -f1)"
    echo '| ID | Lines | Section | Destination | Treatment | Notes |'; echo '|----|---|---|---|---|---|'; printf '%s\n' "$@"; } > map.md
}
R1='| R1 | 1 | Acme | - | dropped | title only |'
R3='| R3 | 7 | Login | Api/openapi.yaml | openapi | |'

fixture
t "import-check: complete import" 0 bash "$IC" map.md; has "OK (2 row(s) checked; 3 in the map)"; has "R1 lines 1 — Acme — title only"
sed -i.bak 's/Three failures lock/Several failures lock/' App/specs/login.md
t "reworded text" 1 bash "$IC" map.md; has "R2: 1 of 3 source lines"; has "5: - Three failures lock the account."
t "--repo checks only that repo" 0 bash "$IC" map.md --repo Api
t "--map-only ignores destinations" 0 bash "$IC" map.md --map-only
t "--repo with an unknown name" 1 bash "$IC" map.md --repo Nope; has "no rows to check for repo 'Nope'"
fixture; : > App/specs/login.md
t "empty destination" 1 bash "$IC" map.md; has "R2: 3 of 3 source lines"
fixture; rm App/specs/login.md
t "missing destination" 1 bash "$IC" map.md; has "does not exist yet: App/specs/login.md"
fixture; echo "one more line" >> source.md
t "source edited after the map" 1 bash "$IC" map.md; has "source changed since the map was made"; has "lines 8-8"
fixture; write_map "$R1" '| R2 | 3-4 | Login | App/specs/login.md | verbatim | |' "$R3"
t "uncovered source line" 1 bash "$IC" map.md --map-only; has "lines 5-5"
fixture; write_map '| R1 | 1 | Acme | - | dropped | |' '| R2 | 3-5 | Login | App/specs/login.md | verbatim | |' "$R3"
t "dropped without a reason" 1 bash "$IC" map.md --map-only; has "R1: a dropped row needs its reason"
while IFS='~' read -r row message; do
  fixture; write_map "$R1" "| R2 | 3-5 | Login | App/specs/login.md | verbatim | |" "$R3" "$row"
  t "bad row: $row" 1 bash "$IC" map.md --map-only; has "$message"
done <<'ROWS'
| R4 | 3-99 | x | App/a.md | verbatim | |~outside the source (1-7)
| R4 | three | x | App/a.md | verbatim | |~Lines must be N or N-M
| R4 | 3 | x | App/a.md | summary | |~Treatment must be
| R4 | 3 | x | ../a.md | verbatim | |~must be a relative path inside
| R4 | 3 | x | a.md | verbatim | |~must start with the repo folder
| R4 | 3 |~too few cells
ROWS
fixture; awk 'BEGIN { for (i = 0; i < 201; i++) print "x" }' > App/AGENTS.md
t "AGENTS.md over 200 lines" 1 bash "$IC" map.md; has "App/AGENTS.md has 201 lines"
fixture
FL_IMPORT_LINT_CMD=false t "OpenAPI linter fails" 1 bash "$IC" map.md; has "does not pass the OpenAPI linter"
FL_IMPORT_LINT_CMD=false FL_IMPORT_SKIP_LINT=1 t "OpenAPI linter skipped" 0 bash "$IC" map.md; has "was NOT validated"
t "no map" 2 bash "$IC" nope.md
t "no arguments" 2 bash "$IC"

# ── source-check ──────────────────────────────────────────────────────────────
SC="$SCRIPTS/source-check.sh"
cat > good.md <<'SPEC'
# Acme

## Project
- **Name:** Acme
- **Problem:** People forget.
- **Users:** Everyone
- **Non-goals:** none
- **Global constraints:** none

## Platforms
- iOS: in
- Backend: in
- Web: out — later

## Foundation — iOS
### Technical stack
Swift
### Hosting/infrastructure
App Store
### General architecture
MVVM
### Planned commands
xcodebuild
### Decisions
SwiftUI. Alternatives: UIKit. Why: less code.

## Foundation — Backend
### Technical stack
Go
### Hosting/infrastructure
Open question: which provider
### General architecture
Hexagonal
### Planned commands
go test
### Decisions
Go. Alternatives: Node. Why: speed.

## Feature: Login
Platforms: iOS, Backend
### Objective
Sign in.
### Scope
In scope: email
Out of scope: social
### Constraints
none
### Acceptance criteria
#### iOS
- [ ] Shows an error
#### Backend
- [ ] Returns 401
### Relevant prior decisions
none

## Contracts
POST /login

## Decisions
### Use email
Alternatives considered: phone
Why: simpler
SPEC
t "source-check: valid spec" 0 bash "$SC" good.md; has "OK (0 warning(s))"; has "2 platform(s) in, 1 feature(s), 1 open question(s)"
while IFS='~' read -r name rc edit message; do
  sed -E "$edit" good.md > bad.md
  t "source-check: $name" "$rc" bash "$SC" bad.md; has "$message"
done <<'CASES'
no project~1~s/^## Project/## Projekt/~no `## Project` section
empty label~1~s/(Users:\*\*).*/\1/~`users:` is empty
missing foundation~1~s/^## Foundation — Backend/## Foundation — Android/~no `## Foundation — Backend` section
empty foundation part~1~s/^MVVM$//~Foundation — iOS: `### general architecture` is empty
no feature~1~s/^## Feature: Login/## Login/~no `## Feature:` section
unknown feature platform~1~s/^Platforms: iOS, Backend/Platforms: iOS, Web/~platform "Web" is not an `in` platform
no criteria for a platform~1~s/^#### Backend/#### Other/~has no `#### Backend` group
criteria without items~1~s/^- \[ \] Returns 401/It works/~for Backend has no `- [ ]` item
no out of scope~1~/^Out of scope/d~Scope has no `Out of scope:` text
open question as criteria~0~s/^- \[ \] Returns 401/Open question: status code/~is only an open question
unknown section~0~s/^## Contracts/## Ideas/~unknown section `## Ideas`
chat language~0~s/^Sign in\.$/As we discussed, sign in./~chat or history language
decision without a reason~0~/^Why: simpler/d~decision `use email` should have
CASES
{ cat good.md; sed -n '/^## Feature/,/^## Contracts/p' good.md | sed '$d'; } > bad.md
t "source-check: duplicated feature" 1 bash "$SC" bad.md; has "feature Login appears twice"
printf '```\n## Not a heading\n```\n' >> good.md
t "source-check: headings inside a code fence do not count" 0 bash "$SC" good.md; lacks "Not a heading"
t "source-check: no file" 2 bash "$SC" nope.md
t "source-check: no arguments" 2 bash "$SC"
