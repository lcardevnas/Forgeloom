#!/usr/bin/env bash
# install.sh: creates what is missing and never overwrites a project's files.
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$WORK" || exit 1

for stack in ios-swift web backend; do
  mkdir "$stack"
  t "install $stack" 0 bash "$ROOT/install.sh" "$stack" "$stack"
  t "$stack AGENTS.md is the stack's" 0 cmp "$stack/AGENTS.md" "$ROOT/knowledge/$stack/AGENTS.md"
  same "$stack CLAUDE.md link" AGENTS.md "$(readlink "$stack/CLAUDE.md")"
done

mkdir own; echo mine > own/AGENTS.md; echo mine > own/CLAUDE.md
t "install in a project with its own files" 0 bash "$ROOT/install.sh" web own
same "own AGENTS.md untouched" mine "$(cat own/AGENTS.md)"
same "own CLAUDE.md untouched" mine "$(cat own/CLAUDE.md)"
t "knowledge goes to its own file" 0 cmp own/forgeloom-web.md "$ROOT/knowledge/web/AGENTS.md"

t "unknown stack" 2 bash "$ROOT/install.sh" android own
t "missing target" 1 bash "$ROOT/install.sh" web nope
