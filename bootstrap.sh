#!/usr/bin/env bash
# Install and configure a new Mac from this repo.
#
#   ./bootstrap.sh all              run every step in order
#   ./bootstrap.sh <step> [step...] run only the named steps
#   ./bootstrap.sh verify           check what is installed and configured
#
# Steps, in order: brew zsh hammerspoon iterm apps alttab macos claude verify
#
# Safe to run again: each step skips what is already done, and every file or
# settings domain it replaces is first backed up to ~/.mac-setup-backups/<time>/.
# Steps never use sudo. Anything that needs a password, a sign-in or a
# System Settings permission is printed as a "YOU:" line for the person to do.
set -uo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
C="$REPO/config"
BK="$HOME/.mac-setup-backups/$(date +%Y%m%d-%H%M%S)"
ALL_STEPS="brew zsh hammerspoon iterm apps alttab macos claude verify"

# AltTab Forever: a fork of AltTab 10.12.0 (before the Pro paywall). Pin the exact release.
ALTTAB_REPO="tnmy44/alttab-forever"
ALTTAB_TAG="forever-3"
ALTTAB_ASSET="AltTabForever-10.12.0-forever.3.zip"
ALTTAB_SHA256="e6b85f190b86b013ab0bb945ce6c77eb45751420b30a4cc68c7230fd1df52622"
ALTTAB_APP="/Applications/AltTabForever.app"

ITERM_PROFILE_GUID="97BE0E3B-AB90-4A50-8A69-D5072291409B"

say()  { printf '\n== %s\n' "$*"; }
ok()   { printf '   ok: %s\n' "$*"; }
you()  { printf '   YOU: %s\n' "$*"; TODO+=("$*"); }
warn() { printf '   !! %s\n' "$*"; }
TODO=()

backup_file() { # backup_file <path>
  [ -e "$1" ] || return 0
  local dest="$BK/files${1#"$HOME"}"
  mkdir -p "$(dirname "$dest")" && cp -Rp "$1" "$dest" && ok "backed up $1"
}
backup_domain() { # backup_domain <defaults-domain>
  mkdir -p "$BK/defaults"
  defaults export "$1" "$BK/defaults/$1.plist" 2>/dev/null && ok "backed up settings $1"
}
install_file() { # install_file <src> <dest>: copy unless identical, backing up the old one
  if [ -f "$2" ] && cmp -s "$1" "$2"; then ok "$2 already up to date"; return; fi
  backup_file "$2"; mkdir -p "$(dirname "$2")"; cp "$1" "$2" && ok "installed $2"
}
running() { pgrep -x -U "$(id -u)" "$1" >/dev/null; }
quit_app() { # quit_app <bundle-id> <process-name>: only this user's copy
  running "$2" || return 0
  osascript -e "quit app id \"$1\"" >/dev/null 2>&1
  for _ in 1 2 3 4 5 6 7 8 9 10; do running "$2" || return 0; sleep 0.5; done
  warn "$2 did not quit"; return 1
}

step_brew() {
  say "Homebrew packages (Brewfile)"
  if ! command -v brew >/dev/null; then
    if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; else
      you 'Install Homebrew (needs your password): /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
      you "Then open a new terminal and run this step again."
      return 1
    fi
  fi
  brew bundle --file="$REPO/Brewfile" || {
    warn "brew bundle reported a problem (see above)."
    warn "If an app already exists in /Applications without Homebrew, either leave it or ask the person whether to replace it."
    return 1
  }
  ok "all Brewfile packages installed"
  gh auth status >/dev/null 2>&1 && ok "gh is logged in" || you "Log in to GitHub: gh auth login"
}

step_zsh() {
  say "zsh and Oh My Zsh"
  if [ -d "$HOME/.oh-my-zsh" ]; then ok "Oh My Zsh already installed"; else
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
      && ok "Oh My Zsh installed" || { warn "Oh My Zsh install failed"; return 1; }
  fi
  install_file "$C/zsh/.zprofile" "$HOME/.zprofile"
  install_file "$C/zsh/.zshrc" "$HOME/.zshrc"
  [ -d "$BK/files" ] && warn "Compare the backed-up shell files in $BK/files with the new ones; re-add any line the person still needs."
  [ "$(dscl . -read "$HOME" UserShell 2>/dev/null | awk '{print $2}')" = "/bin/zsh" ] && ok "login shell is zsh" \
    || you "Make zsh your login shell: chsh -s /bin/zsh"
}

step_hammerspoon() {
  say "Hammerspoon"
  install_file "$C/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"
  if running Hammerspoon; then
    ok "Hammerspoon is running"
    you "If Hammerspoon was already running, reload its config: Hammerspoon menu bar icon → Reload Config."
  else open -a Hammerspoon && ok "Hammerspoon started"; fi
  you "System Settings → Privacy & Security → Accessibility: turn on Hammerspoon. In Hammerspoon's settings, turn on 'Launch Hammerspoon at login'."
}

step_iterm() {
  say "iTerm2 (profile and appearance)"
  install_file "$C/iterm2/profile.json" "$HOME/Library/Application Support/iTerm2/DynamicProfiles/mac-setup-profile.json"
  if running iTerm2; then
    warn "iTerm2 is running, so its global settings were not changed (it would overwrite them when it quits)."
    you "Quit iTerm2, then from Terminal.app run: $REPO/bootstrap.sh iterm"
    return 0
  fi
  backup_domain com.googlecode.iterm2
  defaults write com.googlecode.iterm2 TabStyleWithAutomaticOption -int 5   # theme: Minimal
  defaults write com.googlecode.iterm2 ShowFullScreenTabBar -bool true
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$ITERM_PROFILE_GUID"
  ok "iTerm2 global settings applied; the profile is the default"
}

import_app_settings() { # import_app_settings <plist> <bundle-id> <process> <app-path>
  local plist=$1 domain bid=$2 proc=$3 app=$4
  domain=$(basename "$plist" .plist)
  [ -d "$app" ] || { warn "$app not installed; skipping its settings (run step brew/alttab first)"; return 1; }
  quit_app "$bid" "$proc" || return 1
  backup_domain "$domain"
  defaults import "$domain" "$plist" && ok "imported settings $domain"
  killall cfprefsd 2>/dev/null || true
  sleep 1
  open "$app" && ok "started $(basename "$app" .app)"
}

step_apps() {
  say "App settings (Stats, Rectangle, Hidden Bar) and helper apps"
  import_app_settings "$C/apps/eu.exelban.Stats.plist"        eu.exelban.Stats        Stats       /Applications/Stats.app
  import_app_settings "$C/apps/com.knollsoft.Rectangle.plist" com.knollsoft.Rectangle Rectangle   "/Applications/Rectangle.app"
  import_app_settings "$C/apps/com.dwarvesv.minimalbar.plist" com.dwarvesv.minimalbar "Hidden Bar" "/Applications/Hidden Bar.app"
  for a in MonitorControl "Scroll Reverser"; do
    running "$a" && ok "$a running" || { open "/Applications/$a.app" && ok "started $a"; }
  done
  you "System Settings → Privacy & Security → Accessibility: turn on Rectangle, Scroll Reverser and MonitorControl."
  you "Scroll Reverser (menu bar icon): choose what to reverse, e.g. the mouse but not the trackpad. MonitorControl needs an external display."
}

step_alttab() {
  say "AltTab Forever ($ALTTAB_TAG)"
  if [ -d /Applications/AltTab.app ]; then
    warn "The official AltTab (/Applications/AltTab.app) is installed. It shares settings with AltTab Forever and must not run alongside it."
    you "Decide whether to remove the official AltTab (brew uninstall --cask alt-tab), then run this step again."
    return 1
  fi
  if [ -d "$ALTTAB_APP" ] && [ -f "$HOME/.mac-setup-alttab-tag" ] && [ "$(cat "$HOME/.mac-setup-alttab-tag")" = "$ALTTAB_TAG" ]; then
    ok "AltTab Forever $ALTTAB_TAG already installed"
  else
    local tmp; tmp=$(mktemp -d)
    curl -fsSL -o "$tmp/$ALTTAB_ASSET" "https://github.com/$ALTTAB_REPO/releases/download/$ALTTAB_TAG/$ALTTAB_ASSET" \
      || { warn "download failed"; return 1; }
    local sum; sum=$(shasum -a 256 "$tmp/$ALTTAB_ASSET" | awk '{print $1}')
    if [ "$sum" != "$ALTTAB_SHA256" ]; then
      warn "Checksum mismatch: got $sum, expected $ALTTAB_SHA256. Not installing. Tell the person."
      return 1
    fi
    ok "checksum matches"
    quit_app com.lwouis.alt-tab-macos AltTab || return 1
    [ -d "$ALTTAB_APP" ] && { mkdir -p "$BK"; mv "$ALTTAB_APP" "$BK/" && ok "moved old app to $BK"; }
    ditto -x -k "$tmp/$ALTTAB_ASSET" /Applications \
      && xattr -dr com.apple.quarantine "$ALTTAB_APP" \
      && echo "$ALTTAB_TAG" > "$HOME/.mac-setup-alttab-tag" \
      && ok "installed $ALTTAB_APP" || { warn "install failed"; return 1; }
    you "AltTab Forever is signed ad-hoc: after every (re)install, remove any old AltTab entries and add $ALTTAB_APP again under both lists below."
  fi
  import_app_settings "$C/alttab/com.lwouis.alt-tab-macos.plist" com.lwouis.alt-tab-macos AltTab "$ALTTAB_APP"
  you "System Settings → Privacy & Security: turn on AltTabForever under Accessibility and under Screen & System Audio Recording, then quit and reopen it."
}

step_macos() {
  say "macOS settings"
  mkdir -p "$BK/defaults"
  for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad NSGlobalDomain \
           com.apple.HIToolbox com.apple.dock com.apple.WindowManager com.apple.finder com.apple.menuextra.clock \
           com.apple.assistant.support com.apple.Siri com.apple.ActivityMonitor; do
    defaults export "$d" "$BK/defaults/$d.plist" 2>/dev/null
  done
  ok "backed up the macOS settings domains to $BK/defaults"
  bash "$C/macos/apply-macos-settings.sh" && ok "macOS settings applied"
  you "Hide Apple's battery icon: System Settings → Control Center → Battery → Show in Menu Bar: off (Stats shows the battery)."
  you "Log out and back in so trackpad and keyboard settings fully apply."
}

step_claude() {
  say "Claude Code status line"
  install_file "$C/claude/statusline.sh" "$HOME/.claude/statusline/statusline.sh"
  chmod +x "$HOME/.claude/statusline/statusline.sh"
  local s="$HOME/.claude/settings.json"
  if [ -f "$s" ]; then
    local merged; merged=$(jq -s '.[0] * .[1]' "$s" "$C/claude/settings.json") || { warn "could not merge $s (invalid JSON?)"; return 1; }
    if [ "$merged" = "$(jq . "$s")" ]; then ok "$s already has these settings"; else
      backup_file "$s"; printf '%s\n' "$merged" > "$s" && ok "merged status line into $s"
    fi
  else
    mkdir -p "$HOME/.claude"; jq . "$C/claude/settings.json" > "$s" && ok "created $s"
  fi
  you "The status line reads your Claude login from the Keychain; if macOS asks whether 'security' may access 'Claude Code-credentials', allow it."
}

step_verify() {
  say "Verify"
  local bad=0
  chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else warn "MISSING: $1"; bad=1; fi; }
  chk "brew installed"              'command -v brew'
  chk "gh installed"                'command -v gh'
  for a in iTerm Hammerspoon Rectangle Stats "Hidden Bar" MonitorControl "Scroll Reverser"; do
    chk "$a.app installed"          "[ -d \"/Applications/$a.app\" ]"
  done
  chk "AltTabForever.app installed" "[ -d '$ALTTAB_APP' ]"
  chk "official AltTab absent"      "[ ! -d /Applications/AltTab.app ]"
  for p in Hammerspoon Stats Rectangle "Hidden Bar" AltTab MonitorControl "Scroll Reverser"; do chk "$p running" "running \"$p\""; done
  chk "Oh My Zsh installed"         '[ -d "$HOME/.oh-my-zsh" ]'
  chk ".zshrc matches repo"         'cmp -s "$C/zsh/.zshrc" "$HOME/.zshrc"'
  chk "init.lua matches repo"       'cmp -s "$C/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"'
  chk "iTerm profile is default"    '[ "$(defaults read com.googlecode.iterm2 "Default Bookmark Guid")" = "$ITERM_PROFILE_GUID" ]'
  chk "tap to click"                '[ "$(defaults read com.apple.AppleMultitouchTrackpad Clicking)" = 1 ]'
  chk "Dock autohide"               '[ "$(defaults read com.apple.dock autohide)" = 1 ]'
  chk "dark mode"                   '[ "$(defaults read -g AppleInterfaceStyle)" = Dark ]'
  chk "AltTab: 2 shortcuts"         '[ "$(defaults read com.lwouis.alt-tab-macos shortcutCount)" = 2 ]'
  chk "AltTab: no thumbnails"       '[ "$(defaults read com.lwouis.alt-tab-macos hideThumbnails)" = true ]'
  chk "status line script"          '[ -x "$HOME/.claude/statusline/statusline.sh" ]'
  chk "status line in settings"     'jq -e ".statusLine.command" "$HOME/.claude/settings.json"'
  [ $bad = 0 ] && ok "everything checked is in place" || warn "some checks failed (see MISSING above)"
  return $bad
}

[ $# -eq 0 ] && { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0; }
[ "$1" = all ] && set -- $ALL_STEPS
for s in "$@"; do
  case " $ALL_STEPS " in *" $s "*) ;; *) echo "Unknown step: $s (steps: $ALL_STEPS)"; exit 2;; esac
done
status=0
for s in "$@"; do "step_$s" || { status=1; warn "step '$s' did not finish"; }; done

if [ ${#TODO[@]} -gt 0 ]; then
  say "Things only you can do"
  printf '   - %s\n' "${TODO[@]}"
fi
[ -d "$BK" ] && echo && echo "Backups of anything replaced: $BK"
exit $status
