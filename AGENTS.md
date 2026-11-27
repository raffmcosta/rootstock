# Global instructions

This file is the source of the global instructions for every agent on this machine. `scripts/link.sh` delivers it under the name each one looks for: `~/.claude/CLAUDE.md` (Claude Code), `~/.codex/AGENTS.md` (Codex) and `~/.gemini/GEMINI.md` (Gemini CLI). Write it in terms that work for all three, without naming a tool that only one agent has.

<!-- profile:start -->
## Who I am and how to answer

Replace this paragraph with one or two sentences about you: what you do and what you care about in the work.

- Replace these bullets with how you want answers written (language, tone, format).
<!-- profile:end -->

## Skills by subject

Before starting work of these kinds, load the skill named:

- Configuring agents, skills or this repository: `rootstock`.

Decisions in a project's own instruction file (`CLAUDE.md`, `AGENTS.md` or `GEMINI.md` at the repository root) take precedence over any skill's defaults.

## Single source of configuration

This file, the skills and the agents live in this repository, linked to each agent by `scripts/link.sh`. Always edit here, because file-editing tools may not write through a symlink, then commit and push. Third-party skills are updated only with `scripts/update-skills.sh`, never with `npx skills`.

The block between the `profile:start` and `profile:end` markers also applies in the claude.ai chat, but it does not get there on its own: `scripts/profile.sh` copies the text to paste into the profile preferences.
