# Codex, Gemini CLI and the shared path

State as of November 2026. These paths have changed more than once: when something does not load,
check each agent's current documentation before changing the scripts.

## Shared path: `~/.agents/skills/`
- It is the Agent Skills standard (agentskills.io) alias for user skills. Codex and Gemini CLI read it.
- `link.sh` creates one symlink per repo skill there, except those in `sources.json -> claude_only`.
- The same folder is where `npx skills` keeps the copies it installs. When linking, anything with
  the same name is moved to `~/.agents/backups/link-<date>/`. Do not run `npx skills add/update`
  afterwards.
- Claude Code does not read `~/.agents/skills`; it stays on `~/.claude/skills`.

## Codex
- User skills: `~/.agents/skills/`. Repository skills: `.agents/skills/` in the project.
- Global instructions: `~/.codex/AGENTS.md` (linked to the repo's `AGENTS.md`). In a project: `AGENTS.md`.
- Subagents are `.toml` files in `~/.codex/agents/`: the repo's `agents/*.md` do not apply.
- Skills are identified by `name`. Two skills with the same `name` are not merged; both can appear.
- There are reports of builds where `~/.agents/skills` stopped being discovered. If skills do not
  show up, check with `/skills` and the documentation first.

## Gemini CLI
- User skills: `~/.gemini/skills/` or the `~/.agents/skills/` alias. With the same skill in both,
  `~/.agents/skills/` takes precedence and the other copy is shadowed: keep it in the shared path
  only. `link.sh` warns when it finds a repo skill in `~/.gemini/skills` or `~/.codex/skills`.
- Global instructions: `~/.gemini/GEMINI.md` (linked to the repo's `AGENTS.md`).
- `/skills list` shows what was discovered; `/skills reload` re-reads the folders.
- `gemini skills link <repo>` does the same symlink work into `~/.gemini/skills`. Do not combine it
  with `link.sh`, for the duplicate reason above.
- Antigravity reads other folders (`~/.gemini/antigravity/skills/`), not the shared path.

## Marketplace routes (machines without the symlinks)
`scripts/init.sh` writes the manifests. Use these routes only where `link.sh` was not run: the same
repository through symlinks and through a plugin or extension shows every skill twice.

- **Codex**: `.codex-plugin/plugin.json` (`"skills": "./skills/"`) and the repo marketplace at
  `.agents/plugins/marketplace.json`. Add with `codex plugin marketplace add <owner>/<repo>`, install
  from `/plugins`, refresh with `codex plugin marketplace upgrade`. The ChatGPT desktop app lists the
  marketplace as a source. Confirmed in November 2026: it installs and works in Codex CLI and in the
  ChatGPT desktop app. It does NOT reach the ChatGPT phone app: the marketplace is registered on the
  machine, not in the account (tested on a personal account without a paid plan). Tell the user so
  instead of promising phone sync. Not documented: credentials for private repositories. The
  documented route into an account is publishing to a workspace, which needs an admin.
- **Gemini CLI**: `gemini-extension.json` at the repository root. Install with
  `gemini extensions install https://github.com/<owner>/<repo> --auto-update`; update with
  `gemini extensions update --all`. The extension carries `skills/`, `agents/` (sub-agents are a
  preview feature) and `AGENTS.md` as its context file. Extensions are documented for the CLI only;
  nothing reaches the Gemini web or phone app.
- The Gemini route was written from the documentation and is not confirmed in use. Say so to the
  user, and verify with the agent's own listing command after installing.

## Global instructions
- One file in the repo (`AGENTS.md`), three names by symlink. Each agent only looks for its own name;
  the content is the same.
- `link.sh` never replaces an `AGENTS.md` or `GEMINI.md` that already exists: it warns, and the user
  merges the content into the repo and deletes the old file to link it.
- The text has to work for all three agents: no tool names that belong to a single agent.

## What is not portable
- Subagents (each agent has its own format).
- A single plugin manifest: each vendor has its own, which is why the repository carries three.
- Hooks, settings and permissions.

## References
- https://agentskills.io
- https://developers.openai.com/codex/skills
- https://geminicli.com/docs/cli/skills/
- https://developers.openai.com/plugins/build/plugins
- https://geminicli.com/docs/extensions/reference/
