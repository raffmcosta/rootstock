<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/header-dark.svg">
    <img src="assets/header-light.svg" alt="rootstock: one root, every agent. ASCII drawing of one rooted trunk with three grafted branches." width="860">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/raffmcosta/rootstock/generate"><img src="https://img.shields.io/badge/use_this-template-2da44e?style=flat&labelColor=555d66" alt="Use this template" height="24"></a>
  <a href="#what-reaches-where"><img src="https://img.shields.io/badge/agents-Claude_Code_%C2%B7_Codex_%C2%B7_Gemini_CLI-24292f?style=flat&labelColor=555d66" alt="Agents: Claude Code, Codex, Gemini CLI" height="24"></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/platform-macOS_%C2%B7_Linux-24292f?style=flat&labelColor=555d66" alt="Platform: macOS and Linux" height="24"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-24292f?style=flat&labelColor=555d66&logo=github&logoColor=white" alt="License: MIT" height="24"></a>
  <a href="README.pt-BR.md"><img src="https://img.shields.io/badge/leia-pt--BR-24292f?style=flat&labelColor=555d66" alt="Leia em português" height="24"></a>
</p>


# Your skills, wherever your agent runs

Agent skills live in a folder on your computer. Nothing else sees that folder: not the other agents you have installed, not your account in the cloud. A skill you wrote this morning in Claude Code does not exist for Codex, in the web chat, in the phone app or in a cloud session.

Rootstock is a repository layout that fixes this without installing anything. Your skills and instructions live in one git repository. On your computer, Claude Code, Codex and Gemini CLI read it through symlinks. Everywhere your disk does not reach, the vendor's own plugin system pulls it from GitHub.

There is no daemon, no sync service and no CLI to trust. It is git, symlinks, four short shell scripts and the plugin manifests each vendor already expects.

## From your desk to your phone

The phone is where this matters most, and where symlinks cannot help. The Claude app on your phone has no access to your computer. It runs the skills stored in your account, so getting a skill onto the phone means getting it into the account.

Rootstock does that through the plugin marketplace of claude.ai. You add your repository to the account once. After that the path is short:

1. You write or edit a skill at your desk and run `git push`.
2. Your account reads the repository from GitHub.
3. The skill is there in the phone app, in the web chat and in cloud sessions, with your computer turned off.

Two limits to know before you count on it. A skill that calls a program installed on your computer loads on the phone but cannot run there. And how long the account takes to pick up a push is not documented, so a change may take a while to appear.

This route is confirmed for Claude, and so far it is the only one. For OpenAI the marketplace works on the computer, in Codex and in the ChatGPT desktop app, but the plugin does not show up in the ChatGPT phone app (tested in November 2026). For Google there is no route into the Gemini app. The table in [What reaches where](#what-reaches-where) has the details.

## How it fits together

In grafting, the rootstock is the rooted plant that several varieties are grafted onto. Here the repository is the root, and each agent is a graft.

```
                          ~/rootstock   (one git repository)
                         /                                  \
                 symlinks                                    git push
                    |                                           |
   ON YOUR COMPUTER                         WHERE YOUR DISK DOES NOT REACH
   -------------------------------          ----------------------------------
   Claude Code    ~/.claude                 claude.ai   web chat, desktop app,
   Codex          ~/.agents/skills                      phone app, cloud sessions
   Gemini CLI     ~/.agents/skills
                                            pulled from GitHub by the vendor's
   live the moment you save                 own plugin marketplace
```

One repository, two transports: links where there is a disk, the marketplace where there is none.


## What reaches where

| Place | Claude | OpenAI | Google |
|---|---|---|---|
| Your computer | `link.sh` | `link.sh` | `link.sh` |
| Another machine | clone and `link.sh` | marketplace | extension |
| Web and phone chat | marketplace | does not arrive on the phone (tested) | no route |

One rule keeps this from turning into duplicates: **one route per place**. On a machine where you ran `link.sh`, the agents already read the repository through symlinks. Adding the same repository there as a plugin or an extension makes every skill appear twice. Use the marketplace route where the symlinks do not reach: your account, your phone, a server, a second machine you would rather not clone to.

### How sure we are

`scripts/init.sh` writes the manifest each vendor expects. Two of the three routes have been used in practice.

| Vendor | Manifest in the repository | What it reaches | State |
|---|---|---|---|
| Anthropic | `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json` | claude.ai chat on web, desktop and phone, and cloud sessions | In use |
| OpenAI | `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json` | Codex CLI and the ChatGPT desktop app, on any machine | Confirmed on the computer. Does not reach the phone app |
| Google | `gemini-extension.json` | Gemini CLI, on any machine | Written from the documentation, not confirmed in use |

### What travels

| Agent | Skills | Global instructions | Subagents |
|---|---|---|---|
| Claude Code | Yes | Yes | Yes |
| Codex | Yes | Yes | No |
| Gemini CLI | Yes | Yes | No |
| claude.ai account | Yes, with the plugin prefix | No (see step 6) | Yes |

Skills travel because `SKILL.md` is an open format that all three agents read, and `~/.agents/skills/` is a shared path that Codex and Gemini CLI both check. Subagents and plugins have a different format at each vendor, so they stay with Claude.

## Requirements

- macOS or Linux. Windows is not supported: the system depends on symlinks.
- git, bash, python3 and rsync. macOS ships all four once the Xcode command line tools are installed.
- A GitHub account.
- At least one of: Claude Code 2.1.273 or newer, Codex, Gemini CLI. The scripts only link the agents whose folder exists.
- For the claude.ai part, a Claude plan with access to plugins in Customize.

A note for zsh, the default macOS shell: it rejects pasted comment lines (`# ...`) with `parse error`. The command blocks below have no comments and can be pasted whole.

## Quick start

### 1. Create your own repository from this one

Click **Use this template** on GitHub and create a new repository. Make it **private**: it will hold your personal instructions. Then clone it:

```bash
git clone git@github.com:YOUR-USER/YOUR-REPO.git ~/rootstock
cd ~/rootstock
```

The folder name is up to you. The scripts find the repository from their own location.

### 2. Name your plugin

```bash
scripts/init.sh my-plugin "Your Name"
```

The name takes lowercase letters, digits and hyphens. It becomes the prefix of your skills in claude.ai: with `ana`, the skill `review` shows up as `ana:review`. The script writes the manifests for the three vendors: Claude plugin and marketplace, Codex plugin and marketplace, and Gemini CLI extension.

### 3. Bring in the skills you already have

Copy each existing skill into the repository. The `-L` flag matters: skills installed with `npx skills` are symlinks, and without it you would copy the link instead of the content.

```bash
rsync -aL --exclude .git ~/.claude/skills/my-skill/ ~/rootstock/skills/my-skill/
```

Do not copy or touch `~/.claude/skills/synced/`. That folder belongs to the Claude app.

Then list each skill in `sources.json` under `local`:

```json
{
  "upstream": {},
  "local": ["rootstock", "my-skill"],
  "claude_only": [],
  "commits": {}
}
```

You do not need to delete the originals. The link script moves whatever it finds at a target into a backup folder before creating the symlink.

### 4. Write your `AGENTS.md`

`AGENTS.md` holds your global instructions. Each agent receives it under the name it looks for (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`), so write it in terms that work for all three and avoid naming a tool that only one agent has.

Open the file and replace the placeholder text between the `profile:start` and `profile:end` markers with who you are and how you want answers written. Keep the file short. It is loaded into every conversation, including the ones it has nothing to do with, and every extra line dilutes the others.

| Kind of rule | Where it goes |
|---|---|
| Applies to any conversation (language, tone, format) | The profile block in `AGENTS.md` |
| Applies to any coding work | `AGENTS.md`, outside the profile block |
| Applies to one subject (design, writing, a tool) | A skill |
| Applies to one project | The instruction file at the root of that project's repository |

### 5. Link your computer

See what would happen first, then apply:

```bash
scripts/link.sh --dry-run
```

```bash
scripts/link.sh
```

What the script does:

- Creates one symlink per skill in `~/.claude/skills/` and one in `~/.agents/skills/`. It links item by item and never the whole folder, to preserve what the apps keep there.
- Links your agents into `~/.claude/agents/`.
- Points `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.gemini/GEMINI.md` at the repository's `AGENTS.md`.
- Moves whatever already existed at a target into `<agent folder>/backups/link-<date>/`. Nothing is deleted.
- Keeps an `AGENTS.md` or `GEMINI.md` that already exists in Codex or Gemini and is not a link. It only warns. Move the content into the repository's `AGENTS.md`, delete the old file and run the script again.
- Warns when the same skill also lives in `~/.gemini/skills` or `~/.codex/skills`, which would make it appear twice.
- Removes links that point into the repository but are broken, which happens when you delete a skill.

Running it twice gives the same result. Run it again whenever you add, rename or remove a skill.

### 6. Reach your claude.ai account

The web chat, the phone app and cloud sessions cannot read your disk. For them, the repository doubles as a marketplace with one plugin, which step 2 already configured. This is the sync that makes a skill you write on your computer show up on your phone.

Validate, commit and push:

```bash
claude plugin validate ~/rootstock
```

```bash
git add -A
git commit -m "Initial setup"
git push
```

In claude.ai, open Customize > Plugins > Add > Add marketplace and enter `YOUR-USER/YOUR-REPO`. Then add the plugin from the list. For a private repository, claude.ai asks you to connect GitHub and to give the Claude GitHub App access to that repository. The limits are 200 MB and 5,000 files per plugin.

One adjustment on the computer. The account syncs the plugin back into Claude Code as `my-plugin@synced`. Since the same skills already arrive through the symlinks, each one would appear twice (`/review` and `/my-plugin:review`). Disable the synced copy, and do not install the plugin locally with `/plugin install`:

```bash
claude plugin disable my-plugin@synced
```

Global instructions do not reach the account. The chat has its own field for them, the profile preferences in Settings, and it only takes pasted text. This command extracts the profile block from `AGENTS.md` and copies it to the clipboard:

```bash
scripts/profile.sh
```

Paste it in Settings, in the profile preferences. This is the one target with no sync, so repeat the command when the block changes. There is still only one text, stored in `AGENTS.md`.

## Marketplace routes, vendor by vendor

The details behind the table above. Step 6 of the quick start already sets up the Claude route.

### Claude: the account sync

This is the route in step 6, and the one this project was built around.

- You add the marketplace once, in claude.ai > Customize > Plugins. A private repository works after you connect GitHub and give the Claude GitHub App access to it.
- From then on the account reads the repository from GitHub. A `git push` is all it takes to update the skills on the web, on the phone and in cloud sessions.
- Skills arrive with the plugin prefix (`my-plugin:skill`), and the subagents in `agents/` travel with them.
- The account syncs the plugin back to Claude Code on your computer as `my-plugin@synced`. That is the loop you break with `claude plugin disable my-plugin@synced`, because the symlinks already cover that machine.
- Global instructions are not part of a plugin. Rules for a subject belong in a skill, which does travel. Universal rules go into the profile preferences with `scripts/profile.sh`.

### OpenAI: Codex and the ChatGPT desktop app

Codex has its own plugin system with marketplaces that point at a git repository. On a machine without the symlinks:

```bash
codex plugin marketplace add YOUR-USER/YOUR-REPO
```

Then install the plugin from `/plugins` in Codex, or from the plugin directory of the ChatGPT desktop app, where each marketplace shows up as a source. To pull later changes:

```bash
codex plugin marketplace upgrade
```

**So far, the plugin does not reach the phone.** Tested in November 2026: this marketplace installs and works in Codex CLI and in the ChatGPT desktop app, and the plugin installed there does not show up in the ChatGPT phone app. A Codex marketplace is registered on the machine, not in the account, so there is nothing for the phone to pick up. The test ran on a personal account without a paid plan; if you see a different result on another plan, please open an issue.

What is still open:

- **Private repositories.** SSH git URLs are listed as valid sources, but credential handling is not described.
- **ChatGPT on the web.** Not tested. The documented route into an account is publishing the plugin to a workspace, which takes a workspace admin.
- **Updates.** The manifest carries a `version`. If an upgrade does not pick up your changes, raise it in `.codex-plugin/plugin.json`.

Subagents are not included: Codex defines them in its own `.toml` format.

### Google: Gemini CLI

Gemini CLI installs extensions from a GitHub repository that has a `gemini-extension.json` at its root. On a machine without the symlinks:

```bash
gemini extensions install https://github.com/YOUR-USER/YOUR-REPO --auto-update
```

The extension brings the `skills/` folder, the `agents/` folder (sub-agents are a preview feature in Gemini CLI) and `AGENTS.md` as its context file, so the instructions travel too. Installation makes a copy; `--auto-update` keeps it current, or run:

```bash
gemini extensions update --all
```

Unconfirmed points:

- **Private repositories.** The documentation does not say. The install uses git, so your git credentials may be enough.
- **The Gemini app on the web and on the phone.** Extensions are documented for the CLI only. There is no route from this repository into the Gemini app.

For local development, `gemini extensions link <path>` does with one link what `link.sh` does item by item. Pick one of the two on a given machine.

## Day to day

Every edit happens inside the repository, never in the agents' folders. Ask your agent to edit the file at the repository path: file-editing tools may not write through a symlink.

| You want to | What to do |
|---|---|
| Edit a skill | Edit it in `skills/<name>/` |
| Create a skill | Create the folder, add the name to `sources.json` (`local`), run `scripts/link.sh` |
| Keep a skill in Claude only | Add the name to `claude_only`, run `scripts/link.sh` |
| Change global instructions | Edit `AGENTS.md` |
| Change your profile | Edit the block in `AGENTS.md`, run `scripts/profile.sh`, paste in Settings |
| Install a third-party skill | Add it to `sources.json` (`upstream`), run `scripts/update-skills.sh` |
| Update third-party skills | `scripts/update-skills.sh --check` to look, without the flag to download |
| Set up another machine | `git clone`, then `scripts/link.sh` |

Finish with a commit and a push. On the computer the change is live at once, because the symlink points to the file you just edited. In the account it arrives after the push. How long that takes is not documented; if a change does not show up, update the marketplace in Customize > Plugins.

## Third-party skills, with review

A third-party skill is registered with its GitHub repository and the path of the folder inside it:

```json
"upstream": {
  "animate": { "repo": "emilkowalski/skills", "path": "skills/animate" }
}
```

`scripts/update-skills.sh` downloads every upstream skill, syncs it into `skills/` and records the installed commit. It does not commit. It stops so you can review `git diff` first: these are other people's repositories, and some ship scripts. Once you adopt this flow, stop using `npx skills add` and `npx skills update`. They recreate the old symlinks and take the skill out of the repository.

### Pinning a rule onto a third-party skill

When two skills cover the same request, the agent picks by description, and a third-party skill with a broad description can take over requests you wanted handled by your own. Add `description_note` to its entry:

```json
"some-skill": {
  "repo": "owner/repository",
  "path": "some-skill",
  "description_note": "PRECEDENCE: use this skill only when the user names the product. For any other request of this kind, the user's own skills come first."
}
```

The update script re-inserts that line at the end of the skill's description on every update. Editing `SKILL.md` by hand would not last, because the next update overwrites the file.

## `sources.json`

| Key | What it holds |
|---|---|
| `local` | Skills you maintain, edited directly in the repository |
| `upstream` | Third-party skills with their source repository. `update-skills.sh` updates them |
| `claude_only` | Skills that only make sense in Claude. `link.sh` does not link them to Codex or Gemini |
| `commits` | Filled in by `update-skills.sh` with the installed version of each source |

## Skills that work in every agent

- Frontmatter with `name` and `description`. `name` uses lowercase letters, digits and hyphens and equals the folder name.
- Describe the action, not the tool: "edit the file" instead of the name of one agent's tool.
- Paths relative to the skill folder. A fixed `~/.claude/skills/...` in the body breaks the skill in Codex and Gemini. If you cannot fix it, put the skill in `claude_only`.
- One `SKILL.md` per skill folder.
- What applies to a single agent goes into `references/<agent>.md` inside the skill, read on demand.

### How each tool handles names

| Tool | When the folder name and `name` differ |
|---|---|
| Agent Skills standard | Not allowed: `name` must equal the folder name |
| Claude Code and Claude plugins | Registers both names, so the skill shows up twice |
| Codex | Identifies by `name`; two skills with the same `name` both appear |
| Gemini CLI | Identifies by `name`; the higher-precedence folder wins and the other copy is shadowed |

Claude adds the `plugin:` prefix when it lists plugin skills. It should never be written in `name`. A `SKILL.md` in a subfolder of another skill (`examples/`, `.claude/skills/`) is loaded by a Claude plugin as a separate skill.

## Checking that it worked

Broken links (the command should print nothing):

```bash
find ~/.claude/skills ~/.agents/skills -maxdepth 1 -type l ! -exec test -e {} \; -print
```

Number of skills linked for Codex and Gemini (the repository total minus the ones in `claude_only`):

```bash
ls ~/.agents/skills | wc -l
```

Instruction files (all three lines should end in your repository's `AGENTS.md`):

```bash
ls -l ~/.claude/CLAUDE.md ~/.codex/AGENTS.md ~/.gemini/GEMINI.md
```

In each agent, open a new session and list the skills: `/skills` in Claude Code and Codex, `/skills list` in Gemini CLI. Each skill should appear once.

## Field notes: what goes wrong

| Symptom | Cause | Fix |
|---|---|---|
| `zsh: parse error near ')'` when pasting commands | A comment line was pasted along | Paste only the commands |
| Skill appears twice in Claude Code | The plugin synced from the account is active | `claude plugin disable my-plugin@synced` |
| Skill appears twice under similar names | `name` in `SKILL.md` differs from the folder name | Make `name` equal the folder name |
| An unknown skill appeared in the account | A `SKILL.md` in a subfolder of another skill | Remove the subfolder |
| Skill appears twice in Gemini or Codex | It also exists in `~/.gemini/skills` or `~/.codex/skills` | Remove it there; `link.sh` names them |
| Skill missing on the phone | Plugin not added to the account, or no push | Check Customize > Plugins and `git status` |
| Plugin missing in the ChatGPT phone app | A Codex marketplace is registered on the computer, not in the account | No fix so far; see the OpenAI section |
| The agent fails to edit a skill | It tried to write through the symlink | Edit at the repository path |
| `link.sh` says `AGENTS.md` or `GEMINI.md` was kept | A real file already existed in that agent | Move its content into the repository's `AGENTS.md`, delete it, run again |
| Private repository not accepted in step 6 | The GitHub App has no access to it | Grant access in the Claude GitHub App settings |
| `git push` fails with `the remote end hung up unexpectedly` | Repository too large for the default buffer | `git config http.postBuffer 524288000` and retry |

## What this does not cover

- Subagents are not portable. The agents in the repository serve Claude (and Gemini CLI through the extension route, as a preview feature); Codex uses its own `.toml` files.
- Global instructions do not reach the claude.ai account. There you have the profile preferences and the plugin's skills.
- Declaring the marketplace in a project's `.claude/settings.json` (`extraKnownMarketplaces`, `enabledPlugins`) has no effect in cloud sessions. Add it through claude.ai, as in step 6.
- A skill that depends on a program installed on your computer, such as a CLI, loads in the account but cannot run in cloud sessions.
- MCP servers do not travel with the plugin. To have them everywhere, add them as claude.ai connectors and remove the local copy.
- Settings, hooks and permissions stay with each agent.

## Status

This setup is in use on macOS with Claude Code and the claude.ai marketplace, and the scripts are tested on macOS and Linux. The Codex marketplace is confirmed on the computer (Codex CLI and the ChatGPT desktop app) and does not reach the ChatGPT phone app. The Gemini CLI extension has not been tested. The Codex and Gemini CLI paths follow each tool's documentation as of November 2026, and both tools have changed their skill folders more than once. If skills do not show up in one of them, check its current documentation before changing the scripts, and open an issue.

## Layout

```
rootstock/
├── AGENTS.md                (global instructions, single source)
├── sources.json             (origin of each skill)
├── skills/
│   └── rootstock/           (teaches your agent to maintain this system)
├── agents/                  (subagents, Claude only)
├── scripts/
│   ├── init.sh              (names your plugin, writes the manifests)
│   ├── link.sh              (links the repository to the agents)
│   ├── profile.sh           (copies the profile block for claude.ai Settings)
│   └── update-skills.sh     (updates third-party skills)
├── .claude-plugin/          (Claude marketplace and plugin)
├── .codex-plugin/           (Codex plugin)
├── .agents/plugins/         (Codex marketplace)
├── gemini-extension.json    (Gemini CLI extension)
└── assets/                  (README header; safe to delete in your copy)
```

The bundled `rootstock` skill documents the whole system for your agent. With it, you can ask in plain language: "add this skill to my rootstock", "why does this skill show up twice?", "update my third-party skills".

## Contributing

Issues and pull requests are welcome, most of all reports from people using the Codex marketplace or the Gemini extension route: whether private repositories work, how updates arrive, and what reaches the web and phone apps.

## License

MIT. See [LICENSE](LICENSE).
