#!/usr/bin/env bash
# Updates the third-party skills listed in sources.json ("upstream").
# Usage:
#   scripts/update-skills.sh --check   -> only checks whether the source repos have new commits
#   scripts/update-skills.sh           -> downloads, syncs into skills/ and shows the diff (does NOT commit)
# Then review with `git diff --stat` / `git diff` and commit.
# To undo: `git checkout -- skills && git clean -fd skills`.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE="$REPO/.cache/upstream"
MODE="${1:-sync}"
mkdir -p "$CACHE"

repos=$(python3 -I -c '
import json,sys
d=json.load(open(sys.argv[1]))
print("\n".join(sorted({v["repo"] for v in d.get("upstream",{}).values()})))' "$REPO/sources.json")

changed=0
for r in $repos; do
  dir="$CACHE/${r//\//__}"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" fetch -q --depth 1 origin HEAD
  else
    git clone -q --depth 1 "https://github.com/$r.git" "$dir"
    git -C "$dir" fetch -q --depth 1 origin HEAD
  fi
  new=$(git -C "$dir" rev-parse FETCH_HEAD)
  old=$(python3 -I -c 'import json,sys;print(json.load(open(sys.argv[1])).get("commits",{}).get(sys.argv[2],""))' "$REPO/sources.json" "$r")
  if [ "$new" != "$old" ]; then
    changed=1
    echo "* $r: ${old:0:7} -> ${new:0:7}"
  fi
  if [ "$MODE" != "--check" ]; then
    git -C "$dir" reset -q --hard FETCH_HEAD
  fi
done

if [ "$MODE" = "--check" ]; then
  if [ $changed = 0 ]; then echo "Everything is up to date."; else echo "There are updates. Run scripts/update-skills.sh to apply them."; fi
  exit 0
fi

# Syncs each skill and records the commits; lists new skills found in the source repos.
python3 -I - "$REPO" "$CACHE" <<'PY'
import json, os, subprocess, sys
repo, cache = sys.argv[1], sys.argv[2]
src = os.path.join(repo, "sources.json")
d = json.load(open(src))
d.setdefault("upstream", {}); d.setdefault("local", []); d.setdefault("commits", {})
known = set(d["upstream"]) | set(d["local"])

def apply_note(path, note):
    """Re-inserts the note at the end of the description (YAML block "description: |") of SKILL.md. Idempotent."""
    lines = open(path, encoding="utf-8").read().split("\n")
    if any(note in l for l in lines): return
    if not lines or lines[0].strip() != "---": return
    end = next((i for i in range(1, len(lines)) if lines[i].strip() == "---"), None)
    start = next((i for i in range(1, end or 0) if lines[i].startswith("description:")), None)
    if end is None or start is None or lines[start].split(":", 1)[1].strip() not in ("|", "|-", ">", ">-"):
        print(f"  ! description_note not applied to {path}: description is not a YAML block"); return
    stop = next((i for i in range(start + 1, end) if lines[i] and not lines[i].startswith((" ", "\t"))), end)
    indent = lines[start + 1][: len(lines[start + 1]) - len(lines[start + 1].lstrip())] or "  "
    lines.insert(stop, indent + note)
    with open(path, "r+", encoding="utf-8") as f:
        f.seek(0); f.write("\n".join(lines)); f.truncate()

missing, new = [], []
for name, s in d["upstream"].items():
    up = os.path.join(cache, s["repo"].replace("/", "__"), s["path"])
    if not os.path.isfile(os.path.join(up, "SKILL.md")):
        missing.append(f'{name} ({s["repo"]}/{s["path"]})'); continue
    # Repo and plugin metadata from upstream stay out: a nested .claude-plugin would confuse your own plugin,
    # and a nested .claude folder brings duplicated skills along.
    subprocess.run(["rsync", "-a", "--delete", "--delete-excluded",
                    "--exclude", ".git", "--exclude", ".DS_Store", "--exclude", ".github",
                    "--exclude", ".claude-plugin", "--exclude", ".cursor-plugin", "--exclude", "node_modules",
                    "--exclude", ".claude",
                    up.rstrip("/") + "/", os.path.join(repo, "skills", name) + "/"], check=True)
    if s.get("description_note"):
        apply_note(os.path.join(repo, "skills", name, "SKILL.md"), s["description_note"])
for r in sorted({s["repo"] for s in d["upstream"].values()}):
    root = os.path.join(cache, r.replace("/", "__"))
    d["commits"][r] = subprocess.check_output(["git", "-C", root, "rev-parse", "HEAD"], text=True).strip()
    sk = os.path.join(root, "skills")
    if os.path.isdir(sk):
        for n in sorted(os.listdir(sk)):
            if os.path.isfile(os.path.join(sk, n, "SKILL.md")) and n not in known:
                new.append(f"{n} ({r})")
with open(src, "w", encoding="utf-8") as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
    f.write("\n")
if missing: print("\n! Skills missing from their source repo (renamed or removed?):\n  " + "\n  ".join(missing))
if new: print("\n+ New skills in the source repos (not installed; add them to sources.json if you want them):\n  " + "\n  ".join(new))
PY

"$REPO/scripts/link.sh" >/dev/null
echo
git -C "$REPO" status --short skills sources.json | head -50
echo
echo "Review with: git -C $REPO diff --stat   (and git diff for the content). Then commit and push."
