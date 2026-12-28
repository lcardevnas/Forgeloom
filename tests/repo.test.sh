#!/usr/bin/env bash
# Coherence of the repo: what has to change together, did.
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$ROOT" || exit 1
STACKS="ios-swift web backend"

# ── Manifests ─────────────────────────────────────────────────────────────────
MARKET=.claude-plugin/marketplace.json
VERSION="$(jq -r .metadata.version $MARKET)"
t "the version is X.Y.Z" 0 grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' <(echo "$VERSION")
same "the marketplace lists every plugin folder" "$(ls plugins)" "$(jq -r '.plugins[].name' $MARKET | sort)"
for p in $(ls plugins); do
  manifest="plugins/$p/.claude-plugin/plugin.json"
  same "$p: version" "$VERSION" "$(jq -r .version "$manifest")"
  same "$p: name" "$p" "$(jq -r .name "$manifest")"
  same "$p: marketplace source" "./plugins/$p" "$(jq -r --arg p "$p" '.plugins[] | select(.name == $p).source' $MARKET)"
done

# ── Shared pieces are links, never copies ─────────────────────────────────────
same "no broken links" "" "$(find . -path ./.git -prune -o -type l ! -exec test -e {} \; -print)"
for s in $STACKS; do
  same "$s: hooks" ../../common/hooks "$(readlink "plugins/$s/hooks")"
  same "$s: knowledge" "../../knowledge/$s" "$(readlink "plugins/$s/knowledge")"
  for f in common/agents/*.md common/skills/*; do
    same "$s: ${f#common/}" "../../../$f" "$(readlink "plugins/$s/${f#common/}")"
  done
done
same "commands live only in plugins/fl" plugins/fl/commands "$(find plugins -name commands)"

# ── Working rules: one text everywhere ────────────────────────────────────────
rules() { awk '/^## Working rules$/ { on = 1; print; next } on && /^(## |```)/ { exit } on && NF' "$1"; }
no_ui() { grep -F -- '- **Design.** This repo writes no UI' "$1"; }
CANON=plugins/fl/commands/init.md
RULES="$(rules $CANON)"; NO_UI="$(no_ui $CANON)"
t "the canonical rules were found" 0 test "$(echo "$RULES" | grep -c '^- \*\*')" -ge 10
t "the no-UI Design rule was found" 0 test -n "$NO_UI"
for f in plugins/fl/commands/define.md plugins/fl/commands/import.md prompts/chat-to-charter.md prompts/import-spec.md prompts/init-repo.md; do
  same "$f: Working rules" "$RULES" "$(rules "$f")"
  same "$f: no-UI Design rule" "$NO_UI" "$(no_ui "$f")"
done
for s in ios-swift web; do same "knowledge/$s: Working rules" "$RULES" "$(rules "knowledge/$s/AGENTS.md")"; done
same "knowledge/backend: Working rules, with the no-UI Design rule" \
  "$(echo "$RULES" | grep -v '^- \*\*Design\.')
$NO_UI" "$(rules knowledge/backend/AGENTS.md | grep -v '^- \*\*Design\.'; no_ui knowledge/backend/AGENTS.md)"
same "README: one row per rule" "$(echo "$RULES" | sed -nE 's/^- \*\*([^*]+)\.\*\*.*/\1/p')" \
  "$(awk '/^## Working rules$/ { on = 1; next } on && /^## / { exit } on' README.md | sed -nE 's/^\| ([A-Z][^|]*[^ |]) +\|.*/\1/p' | grep -vx Rule)"

# ── Knowledge entries and the skills and subagents they describe ──────────────
incomplete_entries() { # entries without their three parts
  awk '
    function close_entry() { if (e != "" && !(o && i && n)) print e; e = ""; o = i = n = 0 }
    /^## /  { close_entry(); on = ($0 == "## Skills" || $0 == "## Subagents"); next }
    /^### / { close_entry(); if (on) e = $2; next }
    /^- \*\*Objective\*\*/ { o = 1 }
    /^- \*\*Must (include|review|explicitly review)/ { i = 1 }
    /^- \*\*Must never/ { n = 1 }
    END { close_entry() }' "$1"
}
entries() { awk -v s="## $2" '/^## / { on = ($0 == s) } on && /^### / { gsub(/`/, "", $2); print $2 }' "knowledge/$1/AGENTS.md" | sort; }
own() { find "plugins/$1/$2" -mindepth 1 -maxdepth 1 ! -type l ! -name .DS_Store -exec basename {} .md \; | sort; }
for s in $STACKS; do
  same "knowledge/$s: every entry has its three parts" "" "$(incomplete_entries "knowledge/$s/AGENTS.md")"
  same "knowledge/$s: one entry per skill" "$(own "$s" skills)" "$(entries "$s" Skills)"
  same "knowledge/$s: one entry per subagent" "$(own "$s" agents)" "$(entries "$s" Subagents)"
done

# ── Front matter: Claude Code drops a skill or subagent without it ────────────
field() { awk -v k="$2:" 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } index($0, k) == 1 { sub(/^[^:]*:[ ]*/, ""); print; exit }' "$1"; }
for f in common/skills/*/SKILL.md plugins/*/skills/*/SKILL.md; do
  same "$f: name" "$(basename "$(dirname "$f")")" "$(field "$f" name)"
  t "$f: description" 0 test -n "$(field "$f" description)"
done
for f in plugins/*/agents/*.md; do
  same "$f: name" "$(basename "$f" .md)" "$(field "$f" name)"
  t "$f: description" 0 test -n "$(field "$f" description)"
done
for f in plugins/fl/commands/*.md; do t "$f: description" 0 test -n "$(field "$f" description)"; done

# ── Syntax ────────────────────────────────────────────────────────────────────
while IFS= read -r f; do
  case "$f" in
    *.sh)
      t "$f: syntax" 0 bash -n "$f"
      [ "$f" = tests/repo.test.sh ] || same "$f: bash 3.2 only" "" "$(grep -nE '\b(mapfile|readarray)\b|(declare|local|typeset) -[a-zA-Z]*A' "$f")" ;;
    *.json) t "$f: valid JSON" 0 jq empty "$f" ;;
    *.py)   t "$f: syntax" 0 python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$f" ;;
  esac
done < <(find . -path ./.git -prune -o -type f -print | sed 's|^\./||')
