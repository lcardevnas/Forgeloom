#!/usr/bin/env bash
# Runs the test suite: tests/run.sh [name ...]      (names: hooks, fl-scripts, install, apple-ui, repo; default: all)
# Offline and side-effect free: fixtures live in a temp folder, and OSV.dev and Xcode are replaced by fakes.
set -u
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 2

for bin in git jq python3; do
  command -v "$bin" >/dev/null 2>&1 || { echo "tests: '$bin' is required" >&2; exit 2; }
done

[ $# -gt 0 ] || set -- hooks fl-scripts install apple-ui repo
FAILED=""
for name in "$@"; do
  echo "== $name"
  bash "./$name.test.sh" || FAILED="$FAILED $name"
done
if [ -n "$FAILED" ]; then echo "tests: FAILED:$FAILED"; exit 1; fi
echo "tests: OK"
