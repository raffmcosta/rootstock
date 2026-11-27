#!/usr/bin/env bash
# Names your plugin and writes the manifest each vendor expects:
#   Claude   .claude-plugin/marketplace.json, .claude-plugin/plugin.json
#   OpenAI   .codex-plugin/plugin.json, .agents/plugins/marketplace.json
#   Google   gemini-extension.json
# Usage: scripts/init.sh <plugin-name> ["Your Name"]
# The plugin name becomes the prefix of your skills in claude.ai (plugin-name:skill).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="${1:-}"
OWNER="${2:-$(git config user.name 2>/dev/null || true)}"

if ! printf '%s' "$NAME" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
  echo "Usage: scripts/init.sh <plugin-name> [\"Your Name\"]" >&2
  echo "The name takes lowercase letters, digits and hyphens (example: ana-skills)." >&2
  exit 1
fi

python3 -I - "$REPO" "$NAME" "$OWNER" <<'PY'
import json, os, sys
repo, name, owner = sys.argv[1], sys.argv[2], sys.argv[3]
desc = "Personal skills and agents (single source: this repository)."
files = {
    # Claude: marketplace + plugin (claude.ai account and Claude Code)
    ".claude-plugin/marketplace.json": {
        "name": name, "owner": {"name": owner or name},
        "plugins": [{"name": name, "source": "./", "description": desc}]},
    ".claude-plugin/plugin.json": {"name": name, "description": desc},
    # OpenAI: Codex plugin + repo marketplace (Codex CLI and the ChatGPT desktop app)
    ".codex-plugin/plugin.json": {
        "name": name, "version": "1.0.0", "description": desc, "skills": "./skills/"},
    ".agents/plugins/marketplace.json": {
        "name": name, "interface": {"displayName": name},
        "plugins": [{"name": name, "source": {"source": "local", "path": "./"},
                     "policy": {"installation": "AVAILABLE", "authentication": "ON_INSTALL"},
                     "category": "Productivity"}]},
    # Google: Gemini CLI extension (skills/, agents/ and AGENTS.md as its context file)
    "gemini-extension.json": {
        "name": name, "version": "1.0.0", "description": desc, "contextFileName": "AGENTS.md"},
}
for rel, data in files.items():
    path = os.path.join(repo, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print("wrote " + rel)
PY

echo "Plugin named '$NAME'. Your skills will show up in claude.ai as $NAME:<skill>."
