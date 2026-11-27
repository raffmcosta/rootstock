#!/usr/bin/env bash
# Links this repository to the installed agents with symlinks (idempotent).
# Usage: scripts/link.sh            -> apply
#        scripts/link.sh --dry-run  -> only show what would happen
#
# Targets (an agent is linked only if its folder exists):
#   Claude Code            ~/.claude/skills/*, ~/.claude/agents/*, ~/.claude/CLAUDE.md -> AGENTS.md
#   Codex, Gemini CLI and  ~/.agents/skills/*   (shared path of the Agent Skills standard)
#   compatible agents
#   Codex                  ~/.codex/AGENTS.md   -> AGENTS.md
#   Gemini CLI             ~/.gemini/GEMINI.md  -> AGENTS.md
#
# Skills listed in sources.json -> "claude_only" are not linked into ~/.agents/skills.
# Agents (subagents) go to Claude only: the format is not portable.
# Whatever already exists at a target and is not a link is moved to <agent folder>/backups/link-<date>/.
# Exception: an existing AGENTS.md or GEMINI.md is never replaced; the script only warns.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE="${CLAUDE_HOME:-$HOME/.claude}"
SHARED="${AGENTS_HOME:-$HOME/.agents}"
CODEX="${CODEX_HOME:-$HOME/.codex}"
GEMINI="${GEMINI_HOME:-$HOME/.gemini}"
DOC="$REPO/AGENTS.md"
DRY="${1:-}"
STAMP="link-$(date +%Y%m%d-%H%M%S)"
BACKUPS=""

run() { if [ "$DRY" = "--dry-run" ]; then echo "  [dry] $*"; else "$@"; fi; }

link_one() { # $1 = target in the repo, $2 = destination, $3 = agent root folder
  local src="$1" dst="$2" root="$3"
  local bk="$root/backups/$STAMP"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return 0; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    run mkdir -p "$bk/$(dirname "${dst#$root/}")"
    run mv "$dst" "$bk/${dst#$root/}"
    case "$BACKUPS" in *"$bk"*) ;; *) BACKUPS="$BACKUPS $bk" ;; esac
  fi
  run ln -s "$src" "$dst"
  echo "linked: $dst"
}

link_doc() { # $1 = the agent's instruction file; points to the repo's AGENTS.md
  local src="$DOC" dst="$1"
  if [ ! -e "$src" ]; then return 0; fi
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return 0; fi
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "warning: $dst already exists and is not a link; kept. To link it, move its content into the repo's AGENTS.md and delete the file."
    return 0
  fi
  if [ -L "$dst" ]; then run rm "$dst"; fi
  run ln -s "$src" "$dst"
  echo "linked: $dst"
}

# --- Claude Code ---------------------------------------------------------
if [ -d "$CLAUDE" ]; then
  mkdir -p "$CLAUDE/skills" "$CLAUDE/agents"
  for s in "$REPO"/skills/*/; do
    if [ ! -d "$s" ]; then continue; fi
    s="${s%/}"; link_one "$s" "$CLAUDE/skills/$(basename "$s")" "$CLAUDE"
  done
  for a in "$REPO"/agents/*.md; do
    if [ -e "$a" ]; then link_one "$a" "$CLAUDE/agents/$(basename "$a")" "$CLAUDE"; fi
  done
  if [ -e "$DOC" ]; then link_one "$DOC" "$CLAUDE/CLAUDE.md" "$CLAUDE"; fi
fi

# --- Shared path (~/.agents/skills): Codex, Gemini CLI and compatible agents --
ONLY=" $(python3 -I -c 'import json,sys;print(" ".join(json.load(open(sys.argv[1])).get("claude_only",[])))' "$REPO/sources.json" 2>/dev/null || true) "

if [ -d "$CODEX" ] || [ -d "$GEMINI" ] || [ -d "$SHARED" ]; then
  run mkdir -p "$SHARED/skills"
  for s in "$REPO"/skills/*/; do
    if [ ! -d "$s" ]; then continue; fi
    s="${s%/}"; name="$(basename "$s")"; dst="$SHARED/skills/$name"
    case "$ONLY" in
      *" $name "*)
        if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$s" ]; then
          run rm "$dst"; echo "unlinked (claude_only): $dst"
        fi
        continue ;;
    esac
    link_one "$s" "$dst" "$SHARED"
  done
fi

# --- Global instructions of the other agents -------------------------------
if [ -d "$CODEX" ]; then link_doc "$CODEX/AGENTS.md"; fi
if [ -d "$GEMINI" ]; then link_doc "$GEMINI/GEMINI.md"; fi

# --- Duplicates: same skill in the agent's own folder and in the shared path --
for d in "$GEMINI/skills" "$CODEX/skills"; do
  if [ ! -d "$d" ]; then continue; fi
  for e in "$d"/*; do
    n="$(basename "$e")"
    if [ -d "$REPO/skills/$n" ] && [ -e "$SHARED/skills/$n" ]; then
      echo "warning: '$n' is also in $d; remove it there to avoid a duplicate."
    fi
  done
done

# --- Broken links that point into the repo (skill removed from the repo) -----
for l in "$CLAUDE"/skills/* "$CLAUDE"/agents/* "$SHARED"/skills/*; do
  if [ -L "$l" ] && [[ "$(readlink "$l")" == "$REPO"/* ]] && [ ! -e "$l" ]; then
    run rm "$l"; echo "removed broken link: $l"
  fi
done

for b in $BACKUPS; do echo "Replaced items were moved to: $b"; done
echo "ok"
