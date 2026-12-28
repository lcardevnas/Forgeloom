#!/usr/bin/env bash
# secret-scan, dependency-scan and the pre-commit gate.
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
HOOKS="$ROOT/common/hooks"

# Fake curl: logs "ecosystem name version" and answers like OSV.dev. FAKE_OSV: clean (default) | vuln | down.
mkdir "$WORK/bin"; export OSV_LOG="$WORK/osv.log" PATH="$WORK/bin:$PATH"
cat > "$WORK/bin/curl" <<'CURL'
#!/usr/bin/env bash
while [ $# -gt 0 ]; do [ "$1" = "-d" ] && printf '%s' "$2" | jq -r '"\(.package.ecosystem) \(.package.name) \(.version)"' >> "$OSV_LOG"; shift; done
case "${FAKE_OSV:-clean}" in
  down) exit 6 ;;
  vuln) echo '{"vulns":[{"id":"GHSA-test","aliases":["CVE-2099-1"],"summary":"bad","affected":[{"ranges":[{"events":[{"fixed":"9.9.9"}]}]}]}]}' ;;
  *) echo '{}' ;;
esac
CURL
chmod +x "$WORK/bin/curl"

new_repo() { rm -rf "$WORK/repo"; mkdir "$WORK/repo"; cd "$WORK/repo" || exit 1; git init -q; }
commit_all() { git add -A && git commit -qm base; }

# ── secret-scan ───────────────────────────────────────────────────────────────
A36=abcdefghijklmnopqrstuvwxyz0123456789
added() { printf 'diff --git a/%s b/%s\n--- /dev/null\n+++ b/%s\n@@ -0,0 +7 @@\n+%s\n' "$1" "$1" "$1" "$2" > "$WORK/diff"; }
secret() { # rule content: must be reported as file:line, without printing the value
  added src/a.txt "$2"
  t "secret-scan finds: $1" 1 bash "$HOOKS/secret-scan.sh" "$WORK/diff"
  has "src/a.txt:7  $1"; lacks "$2"
}
no_secret() { added "$1" "$2"; t "secret-scan accepts: $1 $2" 0 bash "$HOOKS/secret-scan.sh" "$WORK/diff"; }

# The values are split so that this file does not trip the scanner (or GitHub's) itself.
secret "AWS access key id" "AKIA""ABCDEFGHIJKLMNOP"
secret "private key (PEM/OpenSSH/PGP)" "-----BEGIN RSA ""PRIVATE KEY-----"
secret "GitHub token" "ghp_""$A36"
secret "Slack token" "xoxb-""1234567890-abc"
secret "Google API key" "AIza""${A36%?}"
secret "Stripe secret key" "sk_live_""$A36"
secret "Anthropic API key" "sk-ant-""$A36"
secret "OpenAI-style API key" "sk-proj-""$A36"
secret "npm auth token" "_authToken=""$A36"
secret "JWT" "eyJ""$A36.eyJ""$A36.$A36"
secret "URL with embedded credentials" "postgres:""//user:hunter22@db.example.com/x"
secret "literal assigned to a sensitive name" "db_password = ""\"correct-horse\""
no_secret src/a.txt 'let password = ProcessInfo.processInfo.environment["DB_PASSWORD_VALUE"]'
no_secret src/a.txt 'password: "${DB_PASSWORD}"'
no_secret src/a.txt "ghp_""$A36  # fl:allow-secret documented example"
no_secret .env.example 'TOKEN='
for f in .env config/.env.production certs/server.pem id_rsa; do
  added "$f" x; t "secret-scan blocks the file $f" 1 bash "$HOOKS/secret-scan.sh" "$WORK/diff"; has "$f:1  credentials/key file"
done
new_repo; echo "ghp_""$A36" > a.txt; commit_all; echo clean > a.txt; git diff -U0 > "$WORK/diff"
t "secret-scan ignores removed lines" 0 bash "$HOOKS/secret-scan.sh" "$WORK/diff"

commit_all; printf 'one\ntwo\n%s\n' "ghp_""$A36" > a.txt; git diff -U0 > "$WORK/diff"
t "secret-scan counts lines inside a hunk" 1 bash "$HOOKS/secret-scan.sh" "$WORK/diff"; has "a.txt:3  GitHub token"

# ── dependency-scan ───────────────────────────────────────────────────────────
depscan() { git add -A; git diff --cached -U0 > "$WORK/diff"; : > "$OSV_LOG"; bash "$HOOKS/dependency-scan.sh" "$WORK/diff"; }
queried() { same "$NAME: queries sent to OSV" "$1" "$(sort "$OSV_LOG")"; }

new_repo; echo '{"dependencies":{"old":"1.0.0"}}' > package.json; commit_all
echo '{"dependencies":{"old":"1.0.0","ranged":"^2.1.0","locked":"^3.0.0"},"devDependencies":{"fromgit":"git+ssh://x"}}' > package.json
echo '{"packages":{"node_modules/locked":{"version":"3.4.5"}}}' > package-lock.json
t "npm: only what changed, lockfile version first" 0 depscan
queried "npm locked 3.4.5
npm ranged 2.1.0"
has "npm fromgit@git+ssh://x: no resolvable version"

new_repo; printf '# comment\n-r other.txt\nDjango_Rest[x]==3.1\nflask>=2.0\nloose\n' > requirements.txt
t "PyPI" 0 depscan
queried "PyPI django-rest 3.1
PyPI flask 2.0"
has "'loose' has no pinned version"

new_repo; printf 'module x\n\nrequire (\n\tgithub.com/a/b v1.2.3\n\tgithub.com/c/d v4.0.0+incompatible\n)\n' > go.mod
t "Go" 0 depscan
queried "Go github.com/a/b 1.2.3
Go github.com/c/d 4.0.0"

new_repo; printf '[[package]]\nname = "mine"\nversion = "0.1.0"\n\n[[package]]\nname = "serde"\nversion = "1.0.1"\nsource = "registry"\n' > Cargo.lock
t "Cargo: skips the local crate" 0 depscan
queried "crates.io serde 1.0.1"

new_repo; echo '{"pins":[{"location":"https://github.com/a/b.git","state":{"version":"1.0.0"}},{"location":"https://github.com/c/d","state":{"branch":"main"}}]}' > Package.resolved
echo '  .package(url: "git@github.com:e/f.git", from: "2.0.0"),' > Package.swift
t "SPM" 0 depscan
queried "SwiftURL github.com/a/b 1.0.0
SwiftURL github.com/e/f 2.0.0"

new_repo; echo x > yarn.lock
t "unsupported managers warn" 0 depscan; has "yarn.lock: package manager not supported"

new_repo; echo '{"dependencies":{"bad":"1.0.0"}}' > package.json
export FAKE_OSV=vuln
t "vulnerable dependency blocks" 1 depscan; has "GHSA-test (CVE-2099-1)"; has "fixed in: 9.9.9"
FL_DEPSCAN_ALLOW=CVE-2099-1 t "allowed advisory passes" 0 depscan
FL_DEPSCAN_ALLOW=CVE-2099 t "an allowed ID must match in full" 1 depscan
FL_SKIP_DEPSCAN=1 t "FL_SKIP_DEPSCAN" 0 depscan; queried ""
t "--check vulnerable" 1 bash "$HOOKS/dependency-scan.sh" --check npm bad v1.0.0
export FAKE_OSV=down
t "OSV down only warns" 0 depscan; has "dependencies NOT checked"
FL_DEPSCAN_STRICT=1 t "OSV down fails in strict mode" 1 depscan
t "--check with OSV down" 3 bash "$HOOKS/dependency-scan.sh" --check npm bad 1.0.0
unset FAKE_OSV
t "--check clean" 0 bash "$HOOKS/dependency-scan.sh" --check npm good 1.0.0
t "--check usage" 2 bash "$HOOKS/dependency-scan.sh" --check npm good

# ── pre-commit gate ───────────────────────────────────────────────────────────
gate() { # cwd command: what Claude Code sends to a PreToolUse hook
  jq -n --arg d "$1" --arg c "$2" '{cwd:$d, tool_input:{command:$c}}' | (cd "$WORK" && bash "$HOOKS/pre-commit-gate.sh")
}
R="$WORK/repo"; LEAK="ghp_""$A36"
new_repo; echo "$LEAK" > leak.txt; git add leak.txt
t "gate blocks a staged secret in the first commit" 2 gate "$R" 'git commit -m x'; has "COMMIT BLOCKED"; lacks "$LEAK"
t "gate ignores other commands" 0 gate "$R" 'git status'
t "gate ignores a mention of commit" 0 gate "$R" 'echo commit'
t "gate finds the commit in a chain" 2 gate "$R" 'npm test && git -c user.name=x commit -m x'
t "gate follows git -C" 2 gate "$WORK" "git -C $R commit -m x"
t "gate follows cd" 2 gate "$WORK" "cd $R && git commit -m x"
t "gate outside a repo" 0 gate "$WORK" 'git commit -m x'
t "gate --git exits 1" 1 bash "$HOOKS/pre-commit-gate.sh" --git
ln -s "$HOOKS/pre-commit-gate.sh" .git/hooks/pre-commit
t "installed as a git hook, it stops a real commit" 1 git commit -m x; has "COMMIT BLOCKED"
git rm -q --cached leak.txt; rm leak.txt; echo ok > ok.txt; git add ok.txt
t "installed as a git hook, it lets a clean commit through" 0 git commit -m x

echo "$LEAK" > new.txt; echo more > other.txt
t "gate anticipates git add -A" 2 gate "$R" 'git add -A && git commit -m x'; has "new.txt:1"
t "gate anticipates git add <path>" 2 gate "$R" 'git add new.txt && git commit -m x'
t "gate scans only the added path" 0 gate "$R" 'git add other.txt && git commit -m x'
rm new.txt other.txt; echo "$LEAK" >> ok.txt
t "gate scans unstaged changes with commit -am" 2 gate "$R" 'git commit -am x'; has "ok.txt:2"
t "gate leaves unstaged changes out of a plain commit" 0 gate "$R" 'git commit -m x'

git checkout -q ok.txt; echo '{"dependencies":{"bad":"1.0.0"}}' > package.json; git add package.json
FAKE_OSV=vuln t "gate blocks a vulnerable dependency" 2 gate "$R" 'git commit -m x'; has "GHSA-test"
FAKE_OSV=down t "gate passes on the warning when OSV is down" 0 gate "$R" 'git commit -m x'; has "NOT checked"

t "hooks.json runs the gate before Bash" 0 jq -er '.hooks.PreToolUse[] | select(.matcher == "Bash") | .hooks[].command' "$HOOKS/hooks.json"
has '${CLAUDE_PLUGIN_ROOT}/hooks/pre-commit-gate.sh'
