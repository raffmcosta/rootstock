#!/usr/bin/env bash
# Extracts the profile block from AGENTS.md (between the profile:start and profile:end markers)
# to paste into the claude.ai profile preferences (Settings), the one target with no sync.
# Usage: scripts/profile.sh   -> prints the text and, where available, copies it to the clipboard
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TXT="$(awk '/<!-- profile:start -->/{f=1;next} /<!-- profile:end -->/{f=0} f' "$REPO/AGENTS.md" | grep -v '^## ' | awk 'NF{p=1} p')"

if [ -z "$TXT" ]; then echo "Profile block not found in AGENTS.md." >&2; exit 1; fi
printf '%s\n' "$TXT"

COPY=""
if command -v pbcopy >/dev/null 2>&1; then COPY="pbcopy"
elif command -v wl-copy >/dev/null 2>&1; then COPY="wl-copy"
elif command -v xclip >/dev/null 2>&1; then COPY="xclip -selection clipboard"
fi
if [ -n "$COPY" ]; then
  printf '%s\n' "$TXT" | $COPY
  echo
  echo "Copied. Paste it in claude.ai > Settings, in the profile preferences."
fi
