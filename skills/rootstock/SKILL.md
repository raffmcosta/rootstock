---
name: rootstock
description: |
  Maintain a rootstock repository: one git repo that is the single source of the user's skills,
  agents and global instructions, linked by symlinks to Claude Code, Codex and Gemini CLI, and
  delivered to the claude.ai account as a plugin. Use when: (1) the user wants to sync skills or
  instructions across machines, phone or different agents; (2) adding, moving, renaming or removing
  a skill under ~/.claude/skills or ~/.agents/skills; (3) editing ~/.claude/CLAUDE.md or a skill
  fails because the path is a symlink; (4) a skill shows up twice (/x and /plugin:x, or duplicated
  in Gemini or Codex); (5) installing or updating third-party skills; (6) a skill is missing on the
  phone or in a cloud session.
---

# Rootstock: single source for agent configuration

## Problem
Each agent reads instructions and skills from its own folder on the computer, and cloud accounts see
none of those folders. The folders also mix what belongs to the user with what installers and apps
manage. Versioning all of it, or replacing whole folders, breaks app sync and updaters.

## First step
Find the repository (its root has `AGENTS.md`, `sources.json` and `scripts/link.sh`) and read its
`README.md` before acting. Every change below happens inside that repository.

## Principles (any agent)
1. **Only the user's own material is in the repo**: the global instruction file, `skills/`, their
   own agents and `sources.json` (origin of each skill and the installed commit). Out: settings,
   hooks, installed plugins, history, sessions, caches and anything with its own updater.
2. **Link per item, never the whole folder**: each skill becomes one symlink at the target. Agent
   skill folders also receive content from apps and installers; replacing them wipes that content.
3. **Copy with dereference**: skills installed by `npx skills` are symlinks into `~/.agents/skills`.
   Use `rsync -aL --exclude .git` (`-L` copies the real content). After that, stop using
   `npx skills update/add`: it recreates the symlink and takes the skill out of the repo.
4. **Always edit in the repo**: file-editing tools may not write through a symlink. Edit the path
   inside the repository, then commit and push.
5. **One target per agent, no overlap**: the same skill in two folders the same agent reads shows up
   twice. Pick one path per agent.
6. **Update third parties with review**: `scripts/update-skills.sh --check` only checks; without the
   flag it syncs (`rsync --delete`) and stops at `git diff` for review before any commit. Upstream
   repo metadata (`.claude-plugin`, `.cursor-plugin`, `.github`, `.claude`) stays out.

## Where each agent reads

| Agent | User skills | Global instructions | How the repo gets there |
|---|---|---|---|
| Claude Code | `~/.claude/skills/` | `~/.claude/CLAUDE.md` | `scripts/link.sh` |
| Codex | `~/.agents/skills/` | `~/.codex/AGENTS.md` | `scripts/link.sh` |
| Gemini CLI | `~/.agents/skills/` (or `~/.gemini/skills/`) | `~/.gemini/GEMINI.md` | `scripts/link.sh` |
| claude.ai account (web, phone, cloud) | plugin | profile preferences | GitHub marketplace, `scripts/profile.sh` |

Away from this computer, the repository is also a Claude marketplace, a Codex marketplace and a
Gemini CLI extension (manifests written by `scripts/init.sh`). One route per place: never symlinks and
a plugin or extension on the same machine.

The three instruction files are symlinks to the repo's `AGENTS.md`: one file, three names.
`link.sh` links an agent only if its folder exists. Details and pitfalls:
- Claude Code and the claude.ai account: `references/claude.md`
- Codex, Gemini CLI and the shared `~/.agents/skills` path: `references/other-agents.md`

## Common tasks

| Task | Steps |
|---|---|
| New skill | Create `skills/<name>/SKILL.md`, add the name to `sources.json -> local`, run `scripts/link.sh` |
| Skill for Claude only | Add the name to `sources.json -> claude_only`, run `scripts/link.sh` |
| Install a third-party skill | Add `{repo, path}` under `sources.json -> upstream`, run `scripts/update-skills.sh`, review the diff |
| Pin a rule onto a third-party skill | Add `description_note` to its upstream entry; `update-skills.sh` re-inserts it on every update |
| Remove a skill | Delete the folder and its `sources.json` entry, run `scripts/link.sh` (it removes the broken links) |
| Change global instructions | Edit `AGENTS.md` |
| Change the profile | Edit the block between `profile:start` and `profile:end` in `AGENTS.md`, run `scripts/profile.sh`, paste in claude.ai Settings |

Finish every change with a commit and a push. Do not commit or push unless the user asked for it.

## Writing skills that work in any agent
- Frontmatter with `name` and `description`. `name` uses lowercase letters, digits and hyphens and
  equals the folder name; a prefixed name (`x:skill`) makes the skill appear twice or fail outside
  Claude.
- Describe the action, not the tool: "edit the file" instead of the name of one agent's tool;
  "delegate to a separate agent, if available" instead of "spawn a subagent".
- Paths relative to the skill folder. No fixed `~/.claude/...` in the body.
- One `SKILL.md` per skill folder. A nested `SKILL.md` (in `examples/`, `.claude/skills/`) is loaded
  by the plugin as a separate skill.
- What applies to a single agent goes into `references/<agent>.md`, read on demand.
- A skill that only makes sense in Claude goes into `sources.json -> claude_only`.

## Shell pitfalls
- `cp -R folder/ target/` on macOS (BSD) copies the **content** of `folder`, not the folder: it
  scatters `SKILL.md`, `scripts/` and the rest at the root of the target. Use `cp -R folder target/`
  (no slash) or `rsync -a folder/ target/folder/`.
- git 2.23 (older Xcode) has no `git init -b`: use `git init && git symbolic-ref HEAD refs/heads/main`.
- A push of around 100 MB fails with `fatal: the remote end hung up unexpectedly`:
  `git config http.postBuffer 524288000` and retry.
- macOS ships bash 3.2: the scripts avoid associative arrays and `mapfile`.
- zsh rejects pasted comment lines (`# ...`) with `parse error`. Give the user commands without
  comments.

## Verification
- No broken links (prints nothing):
  `find ~/.claude/skills ~/.agents/skills -maxdepth 1 -type l ! -exec test -e {} \; -print`
- `scripts/link.sh --dry-run` lists no action when everything is linked.
- In each agent, a new session lists each skill once (see the agent's reference file).
