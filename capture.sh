#!/usr/bin/env bash
# Copy the current Mac's settings into this repo, so the repo stays the single
# source of truth. Run it on a Mac that is set up the way you like, then review
# `git diff` before committing.
#
#   ./capture.sh
#
# What it captures: zsh, Hammerspoon, the default iTerm2 profile, the app
# settings in config/apps and config/alttab, and the Claude Code status line.
# Not captured (edit by hand): Brewfile, config/macos/apply-macos-settings.sh,
# and the iTerm2 global settings in bootstrap.sh.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO"
git config core.hooksPath .githooks 2>/dev/null || true

say() { printf '\n== %s\n' "$*"; }

say "zsh"
cp ~/.zshrc config/zsh/.zshrc
cp ~/.zprofile config/zsh/.zprofile

say "Hammerspoon"
cp ~/.hammerspoon/init.lua config/hammerspoon/init.lua

say "iTerm2 default profile"
python3 -I - "$REPO/config/iterm2/profile.json" <<'EOF'
import json, plistlib, subprocess, sys
raw = subprocess.run(["defaults", "export", "com.googlecode.iterm2", "-"],
                     capture_output=True, check=True).stdout
prefs = plistlib.loads(raw)
guid = prefs.get("Default Bookmark Guid")
prof = next(b for b in prefs["New Bookmarks"] if b.get("Guid") == guid)
# Machine-specific or bookkeeping keys that must not travel with the profile.
for k in ["Dynamic Profile Filename", "Is Dynamic Profile", "Rewritable",
          "Working Directory", "Default Bookmark", "Bound Hosts"]:
    prof.pop(k, None)
def fix(v):  # JSON can't hold plist data/dates
    if isinstance(v, dict): return {k: fix(x) for k, x in v.items()}
    if isinstance(v, list): return [fix(x) for x in v]
    if isinstance(v, (bytes, bytearray)): raise SystemExit("profile contains binary data; not supported")
    return v
json.dump({"Profiles": [fix(prof)]}, open(sys.argv[1], "w"), indent=2, sort_keys=True)
print(f"profile '{prof['Name']}' ({len(prof)} keys)")
EOF

say "App settings"
for f in config/apps/*.plist; do
  python3 -I scripts/clean-plist.py "$(basename "$f" .plist)" "$f"
done
python3 -I scripts/clean-plist.py com.lwouis.alt-tab-macos config/alttab/com.lwouis.alt-tab-macos.plist

say "Claude Code status line"
cp ~/.claude/statusline/statusline.sh config/claude/statusline.sh
# Only the keys this repo manages; other settings (hooks, permissions, ...) stay local.
jq '{theme, statusLine} | with_entries(select(.value != null))' ~/.claude/settings.json > config/claude/settings.json

say "Homebrew packages not in the Brewfile (add them by hand if wanted)"
listed=$(grep -Eo '^(brew|cask) "[^"]+"' Brewfile | sed -E 's/^[a-z]+ "(.*)"/\1/' | sort)
{ brew leaves; brew list --cask; } | sort -u | comm -23 - <(echo "$listed") | sed 's/^/   /' || true

say "Secrets check"
scripts/check-secrets.sh

say "Done. Review with: git diff"
