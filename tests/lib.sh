# Sourced by every *.test.sh. Gives ROOT (the repo), WORK (a temp folder, removed at the end) and:
#   t <name> <exit code> <command...>   runs the command and checks its exit code; output goes to OUT
#   has <text> / lacks <text>           check the output of the last `t`
#   same <name> <expected> <actual>     compares two strings
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
CHECKS=0; FAILS=0; NAME=""; OUT=""

# Isolate from the caller: a git hook exports GIT_DIR, and the user's config may sign commits or set hooks.
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE FL_MODE FL_DEPSCAN_ALLOW FL_DEPSCAN_STRICT FL_SKIP_DEPSCAN FL_IMPORT_LINT_CMD FL_IMPORT_SKIP_LINT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

finish() {
  local rc=$?
  rm -rf "$WORK"
  echo "   $CHECKS checks, $FAILS failed"
  [ "$rc" -eq 0 ] && [ "$FAILS" -eq 0 ] && [ "$CHECKS" -gt 0 ] || exit 1
}
trap finish EXIT

ko() { FAILS=$((FAILS + 1)); echo "FAIL  $1"; printf '%s\n' "$2" | head -20 | sed 's/^/      /'; }
t() {
  local want="$2" rc; NAME="$1"; shift 2
  CHECKS=$((CHECKS + 1))
  OUT="$("$@" 2>&1)"; rc=$?
  [ "$rc" -eq "$want" ] || ko "$NAME: exit $rc, expected $want" "$OUT"
}
has()   { CHECKS=$((CHECKS + 1)); case "$OUT" in *"$1"*) ;; *) ko "$NAME: output lacks '$1'" "$OUT" ;; esac; }
lacks() { CHECKS=$((CHECKS + 1)); case "$OUT" in *"$1"*) ko "$NAME: output should not have '$1'" "$OUT" ;; esac; }
same()  { CHECKS=$((CHECKS + 1)); [ "$2" = "$3" ] || ko "$1" "$(diff <(printf '%s\n' "$2") <(printf '%s\n' "$3"))"; }
