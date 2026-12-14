#!/usr/bin/env bash
# plugins.sh: install the tools plugins.md lists, each from its maker (never vendored).
#   plugins.sh          this machine: npm CLIs, user-scope plugins, the chrome-devtools MCP server
#   plugins.sh --site   inside a website repo: impeccable + taste-skill at local scope
# Re-runnable: what is already there is skipped, so a second run repairs what is missing.
# A failed step is named and the run goes on; exit 1 if any step failed.
# Never passes --yes: a plugin that runs a command at install must be shown to a person.
# Checked by tests/plugins.test.sh, which also fails when this installs something
# plugins.md does not name.
set -uo pipefail

command -v claude >/dev/null 2>&1 || { echo "error: the claude CLI is not on PATH; install Claude Code first" >&2; exit 1; }

fails=0
run() { # run <label> <command...>; stdin is closed so nothing can wait on a prompt
  local label="$1" out; shift
  if out="$("$@" </dev/null 2>&1)"; then echo "installed $label"
  else echo "FAILED $label: $(printf '%s\n' "$out" | tail -n 2 | tr '\n' ' ')"; fails=$((fails + 1)); fi
}
# shortcut: without jq nothing can be read back, so every step runs again; install jq to get the skip.
has_jq() { command -v jq >/dev/null 2>&1; }

npm_tool() { # npm_tool <binary> <package...>
  if command -v "$1" >/dev/null 2>&1; then echo "have $1"; else run "$1" npm i -g "${@:2}"; fi
}
market() { # market <name> <github source>
  if has_jq && claude plugin marketplace list --json </dev/null 2>/dev/null \
      | jq -e --arg n "$1" 'any(.[]; .name == $n)' >/dev/null 2>&1
  then echo "have marketplace $1"; else run "marketplace $1" claude plugin marketplace add "$2"; fi
}
plugin() { # plugin <id> <scope>; a local install belongs to one repo, so it must be this one's
  if has_jq && claude plugin list --json </dev/null 2>/dev/null \
      | jq -e --arg i "$1" --arg s "$2" --arg p "$(pwd -P)" \
          'any(.[]; .id == $i and .scope == $s and ($s != "local" or .projectPath == $p))' >/dev/null 2>&1
  then echo "have $1 ($2)"; else run "$1 ($2)" claude plugin install "$1" --scope "$2"; fi
}

if [ "${1:-}" = "--site" ]; then
  top="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "error: --site runs inside a website repo" >&2; exit 1; }
  cd "$top" || exit 1
  market impeccable pbakaus/impeccable
  market taste-skill Leonxlnx/taste-skill
  plugin impeccable@impeccable local
  plugin taste-skill@taste-skill local
else
  npm_tool playwright-cli @playwright/cli
  npm_tool defuddle defuddle-cli
  npm_tool typescript-language-server typescript-language-server typescript
  market context7-marketplace upstash/context7
  plugin superpowers@claude-plugins-official user
  plugin typescript-lsp@claude-plugins-official user
  plugin context7@context7-marketplace user
  if claude mcp get chrome-devtools </dev/null >/dev/null 2>&1; then echo "have chrome-devtools MCP server"
  else run "chrome-devtools MCP server" claude mcp add --scope user chrome-devtools -- \
      npx chrome-devtools-mcp@latest --no-usage-statistics --no-performance-crux
  fi

  # The two UI plugins are off at user level and on per repo: without the false, a
  # session that only attaches a UI repo loads them and their hooks (plugins.md).
  settings="$HOME/.claude/settings.json"
  off='.enabledPlugins["impeccable@impeccable"] //= false | .enabledPlugins["taste-skill@taste-skill"] //= false'
  if [ -f "$settings" ] && has_jq; then
    if ! jq -e '.enabledPlugins | has("impeccable@impeccable") and has("taste-skill@taste-skill")' "$settings" >/dev/null 2>&1; then
      tmp="$(mktemp)"
      if jq "$off" "$settings" > "$tmp" 2>/dev/null; then
        cp "$settings" "$settings.bak.$(date +%Y%m%d-%H%M%S).plugins"
        mv "$tmp" "$settings"
        echo "set impeccable and taste-skill off at user level (on per website repo)"
      else
        rm -f "$tmp"; echo "FAILED to read $settings; impeccable and taste-skill not set off at user level"; fails=$((fails + 1))
      fi
    fi
  else
    echo "note: impeccable and taste-skill not set off at user level (needs jq and an existing $settings)"
  fi
fi

[ "$fails" -eq 0 ] || { echo "$fails step(s) failed; fix the cause, then run this again"; exit 1; }
