# mac-setup

One place for everything a new MacBook needs: which apps to install, their
settings, and the steps to apply them. An agent (Claude Code or similar) can
follow [AGENTS.md](AGENTS.md) and do the whole setup, stopping only for the
things a person must do (passwords, sign-ins, privacy permissions).

## What it sets up

| Area | What you get | Files |
|---|---|---|
| Homebrew | `gh` and the apps below | [Brewfile](Brewfile) |
| zsh | Oh My Zsh, `robbyrussell` theme, `git` plugin, `grit` / `gritonly` / `gritmain` git-log aliases | [config/zsh](config/zsh) |
| Hammerspoon | Option+1 Chrome, Option+3 iTerm, Option+5 Claude, Option+0 WhatsApp, Option+/ help; Ctrl+Option+S releases a stuck Secure Input lock | [config/hammerspoon](config/hammerspoon) |
| iTerm2 | Default profile: Monaco 12, black background, 10,000-line scrollback, word-jump keys, ⌘F1 drop-down hotkey window; Minimal tab style | [config/iterm2](config/iterm2), `step_iterm` in [bootstrap.sh](bootstrap.sh) |
| Stats | CPU, RAM, disk, battery and clock in the menu bar | [config/apps](config/apps) |
| Rectangle | Window snapping, menu bar icon hidden | [config/apps](config/apps) |
| Hidden Bar | Hides menu bar icons | [config/apps](config/apps) |
| AltTab Forever | Windows-style ⌘⇥ switcher: app icons only, no delay. A fork of AltTab 10.12.0, installed from a pinned, checksummed GitHub release | [config/alttab](config/alttab), `step_alttab` |
| MonitorControl, Scroll Reverser | External display brightness/volume; separate mouse/trackpad scroll direction | [Brewfile](Brewfile) |
| macOS | Tap to click, keyboard and text input, dark mode, Dock, Finder, menu bar clock, Siri | [config/macos/apply-macos-settings.sh](config/macos/apply-macos-settings.sh) |
| Claude Code | Status line with model, context use and 5-hour / 7-day usage | [config/claude](config/claude) |

## Setting up a new Mac

1. Install Homebrew (asks for your password):
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
2. In a new terminal, install the GitHub CLI and log in:
   ```bash
   eval "$(/opt/homebrew/bin/brew shellenv)" && brew install gh && gh auth login
   ```
3. Clone this repo and hand it to an agent, or run it yourself:
   ```bash
   gh repo clone <owner>/mac-setup ~/mac-setup && cd ~/mac-setup
   ```
   ```bash
   ./bootstrap.sh all
   ```
4. Do the "Things only you can do" that the script lists at the end (mostly
   System Settings → Privacy & Security permissions), then log out and back in.

`./bootstrap.sh <step>` runs one step (`brew zsh hammerspoon iterm apps alttab macos claude verify`),
and `./bootstrap.sh verify` checks the result. Every file or setting it replaces is backed up to
`~/.mac-setup-backups/<time>/` first, so it is safe to run again.

## Keeping it up to date

When you change a setting on your Mac and want it here:

```bash
./capture.sh
```

It copies the current settings into `config/`, strips machine-specific values
(window positions, install and analytics IDs, update timestamps), lists Homebrew
packages missing from the Brewfile, and runs the secrets check. Review
`git diff`, then commit. The Brewfile and the macOS settings script are edited
by hand.

## No secrets in this repo

This repo is meant to be shareable. It holds no passwords, tokens, keys, personal
paths or e-mail addresses: the Claude status line, for example, reads the login
from the macOS Keychain at run time. `scripts/check-secrets.sh` scans for these,
and a pre-commit hook runs it on every commit. Enable the hook once per clone:

```bash
git config core.hooksPath .githooks
```

## Credits

- `config/claude/statusline.sh` is [ClaudeCodeStatusLine](https://github.com/daniel3303/ClaudeCodeStatusLine)
  v1.4.4 by Daniel Oliveira, MIT licence ([config/claude/LICENSE.statusline](config/claude/LICENSE.statusline)).
- AltTab Forever is an unofficial fork of [AltTab](https://github.com/lwouis/alt-tab-macos) (GPL-3.0).
  To support the original author, buy AltTab Pro at [alt-tab.app](https://alt-tab.app/).
