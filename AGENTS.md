# Instructions for an agent setting up a Mac

You are setting up a Mac from this repo. The repo is the single source of truth:
install what it lists, configure it the way `config/` says, and nothing more.

## Rules

- **Ask, don't work around.** If something needs a password, `sudo`, a sign-in,
  a macOS permission dialog or System Settings, stop and ask the person to do it
  (give them the exact command or click path). Never try to bypass a permission
  prompt, Gatekeeper or a failed check.
- **Ask before replacing what you didn't expect.** If a step finds an app
  installed some other way, an existing config with lines the repo doesn't have,
  or anything else that doesn't match, show the person and let them decide.
- **Stay in scope.** Don't install extra apps, tools or settings, and don't add
  dev tooling, even if it seems useful. Suggest additions instead.
- **Never install the official AltTab** or `brew install --cask alt-tab`. This
  setup uses AltTab Forever (`step_alttab`); the two share settings and must not
  run side by side.
- **Never commit secrets** if you change the repo: run `scripts/check-secrets.sh`
  and keep the pre-commit hook on (`git config core.hooksPath .githooks`).

## Procedure

1. **Prerequisites.** Check `brew --version` and `gh auth status`. If Homebrew is
   missing, ask the person to run the installer command from README.md step 1
   (it needs their password). If `gh` isn't logged in, ask them to run
   `gh auth login`.
2. **Find out where the agent runs.** If you run inside iTerm2, the `iterm` step
   can't change iTerm's global settings; plan to ask the person to run it from
   Terminal.app at the end.
3. **Run the steps one at a time**, reading each step's output before the next:
   ```bash
   ./bootstrap.sh brew
   ./bootstrap.sh zsh
   ./bootstrap.sh hammerspoon
   ./bootstrap.sh iterm
   ./bootstrap.sh apps
   ./bootstrap.sh alttab
   ./bootstrap.sh macos
   ./bootstrap.sh claude
   ```
   - Lines starting `ok:` are done. `!!` lines are problems: fix what you can
     within these rules, otherwise report them. `YOU:` lines are for the person.
   - After `zsh`, if the old `~/.zshrc` was backed up, diff it against the new
     one and tell the person about any lines that were dropped.
   - `brew` may fail on an app that already exists in /Applications. Ask the
     person whether to keep it or reinstall it with Homebrew.
   - `brew upgrade` of apps may need the terminal to have App Management
     permission (System Settings → Privacy & Security → App Management).
     Ask the person to grant it.
4. **Hand over the person's to-do list.** Collect every `YOU:` line, group them
   (permissions, sign-ins, log out), and give them to the person in one list.
   Wait for them to say it's done.
5. **Verify.** Run `./bootstrap.sh verify`. Every line should be `ok:`. Processes
   such as AltTab or Hammerspoon may need their permissions and a restart first.
   Report anything still missing.

## What is where

- `Brewfile`: everything installed with Homebrew.
- `bootstrap.sh`: one function per step (`step_<name>`). The AltTab Forever
  release (tag, file, SHA-256) is pinned at the top. A download that doesn't
  match the checksum is not installed.
- `config/`: the files and settings each step installs. App settings are XML
  plists named after their `defaults` domain and applied with `defaults import`
  while the app is quit.
- `capture.sh`: the reverse direction, copying a configured Mac's settings back
  into `config/`. Run it only when the person asks to update the repo, then show
  them `git diff` before committing.
