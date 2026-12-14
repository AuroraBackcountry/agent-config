# STATUS — the single source of build truth

> State, not lifecycle: present-tense facts true right now. Never "draft PR", "on branch
> X", "redeploy on merge" — a merge makes those false and nothing re-edits them. History
> lives in `git log` and `~/Vault/decisions/agent-config.md`; this file keeps no changelog.

## Now

Read this block first; it is the whole briefing. Under 20 lines; lines get replaced, not added.

- **Live:** `~/.agents` is the install; the baked global matches source (`./sync.sh --check`).
  STATUS rule: no PR numbers or build ids, 300 lines and 25 KB; here STATUS edits are committed
  straight to main, never queued.
- **Active:** nothing. The standing rule holds — the next change waits for an observed failure.
- **Open:** nothing. impeccable and taste-skill are local-scope installs in infoex-api,
  aurora-backcountry, guideops and guide-ops-marketing only; no user-scope copy, a `false` each
  in `~/.claude/settings.json`.
- **Next:** nothing queued.
- **Where the rest is:** Current state and Known gaps below · decisions in
  `~/Vault/decisions/agent-config.md` · history in `git log`.

## Current state

Public since 2026-07-26 under MIT, but not a product: the README says so outright and
tells readers not to run `install.sh`. It is wired to this machine and changes with my habits;
nobody has forked it. GitHub deletes a PR branch when it merges.

Team machines run the same install, one per operator. Each operator keeps their own vault
and their own gitignored agent files: decisions, session logs and working habits stay with
the person by design, and nothing here shares them. One person opens a branch and finishes
it; the repo itself (code, `STATUS.md`, commits) is the only shared surface.

Two clones on this machine, with different jobs. **`~/.agents` is the canonical clone
and the live install** — settings.json points the hooks there, `~/.claude/skills` and
the global commands symlink there, and it is the only copy anything loads from. But
sessions run from `~/code/agent-config` (every logged `agent-config` session since 2026-07-28;
`_traces-*.md` shows the folder), editing `~/.agents` by absolute path. The
reference checkout is only as fresh as the last push + pull.

- **Rules.** `AGENTS.md` + `rules/ponytail.md` + `overlays/claude-code.md` are baked by
  `sync.sh` into exactly one destination: `~/.claude/CLAUDE.md`. Baked deliberately —
  Cowork skips user-scope imports, so an import-based global would load nothing there.
  Freshness has two mechanisms: the post-commit hook (local commits) and
  `hooks/session-start.sh` (heals pulled drift; every overwrite leaves a `.pre-sync` safety
  copy). The same hook prints a line into the session when the last vault backup did not push
  (with git's reason and the command that retries it), none ran for 2 days, a self-heal failed
  in the last 7 days, or the session repo's
  memory files fail the doctor pass's mechanical checks (`hooks/memory-lint.sh`: the STATUS
  rule via `hooks/status-lint.sh` on STATUS.md and each doc its `Status docs:` line names, a
  CLAUDE.md copy of AGENTS.md, an AGENTS.md over 300 lines / 30 KB or a stale
  `scripts/status-lint.sh` in owned repos, PR numbers or ids in the vault MOC, and in
  auto-memory "STATUS #N", a `MEMORY.md` past the 200 lines or 25 KB that load each session, or
  one trap headline in two files; the folder total is information on stderr); silent when
  healthy. `/save` runs status-lint before writing STATUS. Owned vs guest is one test,
  `hooks/owned.sh` (origin owner), shared by every hook and by repo-intake, memory-checkpoint,
  `/scaffold` and `/save`; gh's viewerPermission is not used (ADMIN on a team org's repo is not
  ownership).
  There is no Codex support (history has it).
  Cursor is manual: `overlays/cursor.md` exists to paste, nothing generates a bundle.
- **Template.** `templates/project/STATUS.md` opens with a `Status docs:` line and a Now block
  (live, active, open, next; under 20 lines, one line per bullet under 300 characters) and
  carries a 300-line and 25 KB ceiling. `scripts/status-lint.sh` (a link to
  `hooks/status-lint.sh`; scaffold copies its content) and `.github/workflows/status-lint.yml`
  check the changed status-doc lines on every PR, `.md`-only ones included. Its
  `.gitignore` (also the seed of the machine-wide ignore) covers `.claude/worktrees/`.
  `/recall` reads Now first and the rest on need; `/save` rewrites Now first and, over the
  ceiling, deletes shipped items and closed gaps before it writes (git holds them). The global
  rule states the same in one sentence, so a repo that already has a STATUS.md follows it once
  it gains the block.
- **Plugins and tools.** `plugins.sh` installs what `plugins.md` lists, each from its maker,
  and skips what is there: the npm CLIs, the user-scope plugins and the chrome-devtools MCP
  server machine-wide (`install.sh` runs it last, then generates the playwright-cli skill), and
  impeccable + taste-skill at local scope with `--site` inside a UI repo. Nothing is vendored.
- **Skills.** Four authored (`repo-intake` — cut to a 7.4 KB kernel, `memory-checkpoint`,
  `standup`, `create-landing-page` — builds with taste-skill, reviews with impeccable, and
  sends a missing one to `plugins.sh --site`), one vendored-and-forked (`defuddle`, shrunk, install line corrected to
  `defuddle-cli`), one vendored (`graphify`), two machine-generated (`playwright-cli`,
  produced by install.sh from the installed `@playwright/cli`; `reverse-engineer-anything`,
  written by `rea setup`/`rea update` from the installed `rea-agents`; both gitignored,
  neither can go stale against its binary). `skills/` is symlinked into `~/.claude/skills`.
  `plasmic-designer`, `apple-design` and loose copies of the six knowledge-work marketing skills
  live only in `aurora-backcountry/.claude/skills/` (its `.claude/` is gitignored), the repo
  that uses them. `~/.claude/skills` is this repo's `skills/`, so `npx skills add -g` writes
  into `~/.agents`, lock file included: a third-party skill that ships a Claude marketplace goes
  in as a plugin at local scope, and one that does not installs from inside the repo that uses
  it, without `-g`.
- **Session-end roles.** `/save` is the single session-end entry point: one git
  take-stock, then STATUS.md (state) and the vault (log, decisions, MOC pointer). Its
  step 3 holds the full STATUS rule; AGENTS.md carries a one-line summary.
  `memory-checkpoint` is mid-session capture plus the doctor pass, of which it holds
  the ONLY copy; repo-intake delegates to it.
- **Hooks.** `commit-lint.sh`: a user-level PreToolUse(Bash) hook; before a `git commit` it runs
  `status-lint.sh --diff HEAD` and hands Claude the breaks as JSON `additionalContext` (Claude
  never sees stderr from a PreToolUse hook that exits 0). Never blocks; any error is exit 0
  and no output; guest repos skipped. `session-end.sh`: one trace entry for repo sessions only, writes no git (the
  `_sessions.log` breadcrumb is gone: nothing read it). `vault-daily.sh`: launchd agent at 17:00 commits and pushes `~/Vault` to the
  private remote (`AuroraBackcountry/vault`); one evidence line per run in
  `~/.cache/vault-daily.log`; a failed push retries once, then logs git's reason.
  The trace safety net is used: sessions read `_traces-*.md` through `/recall`, `/standup` and
  by hand, so it passes the ever-used bar.
- **Vault.** Git-versioned with an off-machine private remote. Its history contains
  no env files (verified against every commit, including everything pushed);
  `~/Vault/.gitignore` fences `*.env` out, and vault-daily refuses to run while an
  env-named file is tracked or the day's changes hold key-shaped text (known prefixes, private
  keys, JWTs). `.gitignore` also fences `*.pem`, `*.key`, `*.p12`, `credentials*.json`.
- **Graphify.** On-demand only, machine-wide: no post-commit hook anywhere, no graph in
  this repo. guideops keeps the only graph (dead repos live in `~/code/_archive/`; drag one back
  to `~/code` to work on it), frozen until a manual `/graphify --update`.
- **Checks.** `tests/session-end.test.sh` (worktree identity, non-repo
  writes-nothing, concurrency, never-commits-the-vault, the `.agents` project-key
  alias) and
  `tests/vault-daily.test.sh` (every exit logs, commit-failure reported, both secrets gates at
  any folder depth and for any file name, quiet-day no-op, a push to a reachable remote, and one
  retry before push-failed, with git's reason and never a URL password, on a dead one) and
  `tests/session-start.test.sh` (silent when healthy, one line per failure kind) and
  `tests/status-lint.test.sh` (each break kind caught, the known look-alikes pass, named side
  docs, `--diff` changed lines only) and
  `tests/commit-lint.test.sh` (each commit form, silent cases, fail-open on every broken part) and
  `tests/memory-lint.test.sh` (each mechanical check, guest repos exempt) and
  `tests/scaffold.test.sh` (the lint lands as a real copy, re-runs add nothing) and
  `tests/plugins.test.sh` (a fresh machine gets every tool, a second run installs nothing, one
  failure does not stop the rest, `--site`, plugins.md names all it installs). No counts here —
  a number in prose that must track code is a drift generator; run them.

## Known gaps

- **Nothing prunes the write surfaces.** Decision files and the monthly
  `_traces-*.md` grow without bound (~15 KB/day when busy) — though `/recall` reads
  only the decisions tail, so growth costs disk, not context.
- **The STATUS rule lives in two places:** in full in `/save` step 3 (memory-checkpoint
  points there) and as a short banner in the template; the project-key rule is stated once, in
  AGENTS.md, with save, recall, repo-intake, memory-checkpoint and standup pointing
  at it and every vault path written as `<project>`.
- **The `.agents` key alias is stated in two languages** — prose in AGENTS.md and a
  branch in `session-end.sh` — kept together by a comment. The shell side has a test;
  a prose-only edit that diverges from it is undetectable, and would split the vault
  silently (`/save` writing one key, the hook another).
- **A status doc's ceiling caps its size, not its open work.** A walk list can trim its text to
  fit or continue in a second named doc; infoex-api's walk list sits at the ceiling and
  continues in a second doc, so its drain, not the lint, decides whether it shrinks.
- No check covers `install.sh` or `sync.sh` (the PreToolUse wiring was run once against a copy
  of settings.json: wires, re-run is a no-op, an old path is replaced).
- **commit-lint reads the repo from `git -C` or the session folder**, never from a
  `cd <dir> &&` in the command, and checks every status-doc change since HEAD, not only the
  paths a `git commit <path>` names. Print only, so the cost is extra lines, never a block.

## Next

Nothing queued.

**Standing rule:** the next change to this repo is triggered by an observed
failure, not by another review pass. Review can find work here indefinitely;
only breakage gets to order it.
