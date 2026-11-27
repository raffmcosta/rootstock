# Claude Code and the claude.ai account

## Claude Code on the computer
- Skills: `~/.claude/skills/<name>` is a symlink to `skills/<name>` in the repo. Agents:
  `~/.claude/agents/*.md`. Instructions: `~/.claude/CLAUDE.md` is a symlink to the repo's `AGENTS.md`.
- `~/.claude/skills/synced/` is where the desktop app syncs the skills of the claude.ai account: do
  not move, edit or replace it. Whatever is deleted there comes back on the next sync.
- File-editing tools may not write through a symlink: edit the path inside the repo.
- Out of the repo: `~/.claude/settings.json`, hooks, installed plugins, history, sessions, caches.

## claude.ai account (web, desktop and phone chat, cloud sessions)
- The repo is a marketplace plus a plugin: `.claude-plugin/marketplace.json` with `source: "./"` and
  a `plugin.json` with the same `name`. `scripts/init.sh <name>` writes both.
- The user adds it in claude.ai > Customize > Plugins > Add > Add marketplace (`owner/repo`). A
  private repo requires connecting GitHub and giving the Claude GitHub App access to it.
- Limits: 200 MB and 5,000 files per plugin.
- `extraKnownMarketplaces` / `enabledPlugins` in a project's `.claude/settings.json` are **not**
  applied in cloud sessions.
- Global instructions do not reach the account. Subject rules belong in a skill, which travels with
  the plugin. Universal rules (language, tone, format) go into the profile preferences in Settings,
  pasted by hand: `scripts/profile.sh` extracts the block marked `profile:start` / `profile:end`
  from `AGENTS.md`.
- A nested `SKILL.md` inside a skill (for example in `examples/` or `.claude/skills/`) is loaded by
  the plugin as a separate skill.
- A skill that depends on a program installed on the computer (a CLI, a local login) loads in the
  account but cannot run in cloud sessions.

## Plugin synced back to the computer
- Account plugins sync into Claude Code on the computer as `<name>@synced` (CLI v2.1.273+),
  duplicating the symlinked skills (`/skill` and `/<name>:skill`). On the computer:
  `claude plugin disable <name>@synced`.
- Do not also install the plugin with `/plugin install`.
- Adding the marketplace in claude.ai may register it on the computer too
  (`~/.claude/plugins/known_marketplaces.json`). That is only the source and loads no skills.

## Verification
- `claude plugin validate <repo path>` answers "Validation passed".
- A new session lists each skill once, without the plugin prefix.
- In a new claude.ai chat, the skills appear with the plugin prefix.

## Notes
- MCP servers that should exist everywhere: add them as claude.ai connectors and remove the local
  copy to avoid duplicates.
- How long the account takes to pick up a push is not documented. If a change does not show up,
  update the marketplace in Customize > Plugins.

## References
- https://code.claude.com/docs/en/plugins/create-marketplace.md
- https://code.claude.com/docs/en/skills.md
- https://code.claude.com/docs/en/memory.md
