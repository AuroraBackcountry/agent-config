#!/usr/bin/env bash
# One runnable check for plugins.sh: what a fresh machine gets, that a second run
# installs nothing, that one failure does not stop the rest, the --site mode, and that
# plugins.md names everything the script installs. claude and npm are stubs that log
# their arguments; nothing leaves the temp dir.
#
#   bash tests/plugins.test.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v jq >/dev/null 2>&1 || { echo "skipped: needs jq"; exit 0; }
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT

fails=0
ok()    { printf '  ok   %s\n' "$1"; }
fail()  { printf '  FAIL %s\n' "$1"; fails=$((fails + 1)); }
check() { [ "$2" = "$3" ] && ok "$1" || fail "$1 — got '$2', want '$3'"; }

mkdir -p "$tmp/bin" "$tmp/tools" "$tmp/state"
ln -s "$(command -v jq)" "$tmp/bin/jq"
cat > "$tmp/bin/claude" <<'EOF'
#!/usr/bin/env bash
# stub: logs each call and where it ran; answers the read-back calls from fixture files
echo "claude $* @$PWD" >> "$STUB_LOG"
case "$*" in
  "plugin list --json")             cat "$STUB_STATE/plugins.json" ;;
  "plugin marketplace list --json") cat "$STUB_STATE/markets.json" ;;
  "mcp get "*)                      grep -qx "$3" "$STUB_STATE/mcp" ;;
  *"${STUB_FAIL:-no-failure-set}"*) echo "stub: refused" >&2; exit 1 ;;
esac
EOF
printf '#!/usr/bin/env bash\necho "npm $*" >> "$STUB_LOG"\n' > "$tmp/bin/npm"
for t in playwright-cli defuddle typescript-language-server; do printf '#!/bin/sh\n' > "$tmp/tools/$t"; done
chmod +x "$tmp/bin/claude" "$tmp/bin/npm" "$tmp/tools/"*

log="$tmp/log"
# run <home> <dir> <extra PATH dir or ""> [args]: a clean log each time
run() {
  : > "$log"; mkdir -p "$tmp/$1/.claude" "$2"
  ( cd "$2" && HOME="$tmp/$1" PATH="$tmp/bin${3:+:$3}:/usr/bin:/bin" STUB_LOG="$log" \
      STUB_STATE="$tmp/state" STUB_FAIL="${STUB_FAIL:-}" bash "$ROOT/plugins.sh" ${4:-} )
}
count() { grep -cF -- "$1" "$log"; }
fresh() { echo '[]' > "$tmp/state/plugins.json"; echo '[{"name":"claude-plugins-official"}]' > "$tmp/state/markets.json"; : > "$tmp/state/mcp"; }

echo "1. a fresh machine gets every machine-wide tool, and no UI plugin"
fresh; echo '{}' > "$tmp/settings-seed"; mkdir -p "$tmp/h1/.claude"; cp "$tmp/settings-seed" "$tmp/h1/.claude/settings.json"
run h1 "$tmp" "" >/dev/null; check "exit 0" "$?" 0
check "playwright CLI"     "$(count 'npm i -g @playwright/cli')" 1
check "defuddle CLI"       "$(count 'npm i -g defuddle-cli')" 1
check "TypeScript server"  "$(count 'npm i -g typescript-language-server typescript')" 1
check "context7 market"    "$(count 'claude plugin marketplace add upstash/context7')" 1
check "superpowers"        "$(count 'claude plugin install superpowers@claude-plugins-official --scope user')" 1
check "typescript-lsp"     "$(count 'claude plugin install typescript-lsp@claude-plugins-official --scope user')" 1
check "context7"           "$(count 'claude plugin install context7@context7-marketplace --scope user')" 1
check "chrome-devtools"    "$(count 'claude mcp add --scope user chrome-devtools -- npx chrome-devtools-mcp@latest --no-usage-statistics --no-performance-crux')" 1
check "no UI plugin"       "$(grep -cE 'install (impeccable|taste-skill)' "$log")" 0
check "never --yes"        "$(grep -cE -- '(--yes| -y( |$))' "$log")" 0
check "UI plugins off at user level" \
  "$(jq -c '[.enabledPlugins["impeccable@impeccable"], .enabledPlugins["taste-skill@taste-skill"]]' "$tmp/h1/.claude/settings.json")" "[false,false]"

echo "2. a machine that has everything: nothing is installed or rewritten"
cat > "$tmp/state/plugins.json" <<EOF
[{"id":"superpowers@claude-plugins-official","scope":"user"},
 {"id":"typescript-lsp@claude-plugins-official","scope":"user"},
 {"id":"context7@context7-marketplace","scope":"user"},
 {"id":"impeccable@impeccable","scope":"local","projectPath":"/some/other/repo"},
 {"id":"taste-skill@taste-skill","scope":"local","projectPath":"$tmp/site"}]
EOF
echo '[{"name":"claude-plugins-official"},{"name":"context7-marketplace"},{"name":"impeccable"},{"name":"taste-skill"}]' > "$tmp/state/markets.json"
echo chrome-devtools > "$tmp/state/mcp"
mkdir -p "$tmp/h2/.claude"
echo '{"enabledPlugins":{"impeccable@impeccable":false,"taste-skill@taste-skill":true}}' > "$tmp/h2/.claude/settings.json"
run h2 "$tmp" "$tmp/tools" >/dev/null; check "exit 0" "$?" 0
check "no install, add or npm" "$(grep -cE '(^npm| install | add )' "$log")" 0
check "a user's own true is kept" "$(jq -c '.enabledPlugins["taste-skill@taste-skill"]' "$tmp/h2/.claude/settings.json")" true
check "no settings backup"   "$(ls "$tmp/h2/.claude" | grep -c bak)" 0

echo "3. --site: UI plugins at local scope, at the repo root, only where this repo lacks them"
git init -q "$tmp/site"
run h2 "$tmp/site/app" "$tmp/tools" --site >/dev/null; check "exit 0" "$?" 0
check "impeccable (other repo's copy does not count)" "$(count "claude plugin install impeccable@impeccable --scope local @$tmp/site")" 1
check "taste-skill already here"  "$(count 'install taste-skill@taste-skill')" 0
check "nothing machine-wide"      "$(grep -cE '(^npm|--scope user|mcp add)' "$log")" 0
fresh
run h2 "$tmp/site" "" --site >/dev/null
check "impeccable market"  "$(count 'claude plugin marketplace add pbakaus/impeccable')" 1
check "taste-skill market" "$(count 'claude plugin marketplace add Leonxlnx/taste-skill')" 1
check "taste-skill"        "$(count "claude plugin install taste-skill@taste-skill --scope local @$tmp/site")" 1

echo "4. --site outside a repo: refuses, installs nothing"
run h2 "$tmp/norepo" "" --site >/dev/null 2>&1; check "exit 1" "$?" 1
check "nothing ran" "$(wc -l < "$log" | tr -d ' ')" 0

echo "5. one failed step is named and the rest still run"
fresh
out="$(STUB_FAIL='typescript-lsp@claude-plugins-official' run h2 "$tmp" "$tmp/tools")"; check "exit 1" "$?" 1
check "names the failure" "$(printf '%s\n' "$out" | grep -c 'FAILED typescript-lsp@claude-plugins-official (user): stub: refused')" 1
check "later step still ran" "$(count 'claude plugin install context7@context7-marketplace --scope user')" 1
check "counts it" "$(printf '%s\n' "$out" | grep -c '^1 step(s) failed')" 1

echo "6. plugins.md names everything plugins.sh installs"
names="$(grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9._-]+' "$ROOT/plugins.sh" | sort -u
         awk '$1=="npm_tool"{for(i=3;i<=NF;i++)print $i} $1=="market"{print $3}' "$ROOT/plugins.sh")"
check "found the names" "$([ "$(printf '%s\n' "$names" | wc -l)" -ge 10 ] && echo yes)" yes
for n in $names; do
  grep -qF -- "$n" "$ROOT/plugins.md" && ok "$n" || fail "$n is installed by plugins.sh but not named in plugins.md"
done

echo
[ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
