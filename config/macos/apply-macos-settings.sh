#!/usr/bin/env bash
# macOS System Settings customizations.
#
# Every setting has a comment saying what it does in System Settings terms,
# followed by the `defaults` command that applies it.
#   - Run the whole file:   bash config/macos/apply-macos-settings.sh
#   - Or apply selectively: read it and run the lines you want.
# Afterwards, log out and back in: trackpad and keyboard settings only fully
# apply after that. The script restarts Dock, Finder and SystemUIServer itself.
# Some values equal the factory default and are kept so the result is the same
# on every Mac; the real customizations are tagged [CUSTOM]. Safe to run twice.

set -u

########################################
# Trackpad  (System Settings → Trackpad)
# Written to both the built-in trackpad domain and the Bluetooth (Magic Trackpad) domain.
########################################
for D in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  # [CUSTOM] Tap to click (instead of having to press the trackpad down)
  defaults write $D Clicking -bool true
  # Secondary click = two-finger click/tap (not bottom-right corner)
  defaults write $D TrackpadRightClick -bool true
  defaults write $D TrackpadCornerSecondaryClick -int 0
  # Three-finger drag: OFF
  defaults write $D TrackpadThreeFingerDrag -bool false
  # Scroll, momentum scroll, pinch-to-zoom, rotate, smart zoom (two-finger double tap): ON
  defaults write $D TrackpadScroll -bool true
  defaults write $D TrackpadMomentumScroll -bool true
  defaults write $D TrackpadPinch -bool true
  defaults write $D TrackpadRotate -bool true
  defaults write $D TrackpadTwoFingerDoubleTapGesture -int 1
  # Swipe between full-screen apps / Mission Control / App Exposé / Launchpad / Show Desktop
  defaults write $D TrackpadThreeFingerHorizSwipeGesture -int 2
  defaults write $D TrackpadThreeFingerVertSwipeGesture -int 2
  defaults write $D TrackpadFourFingerHorizSwipeGesture -int 2
  defaults write $D TrackpadFourFingerVertSwipeGesture -int 2
  defaults write $D TrackpadFourFingerPinchGesture -int 2
  defaults write $D TrackpadFiveFingerPinchGesture -int 2
  # Notification Center: swipe left from the right edge with two fingers
  defaults write $D TrackpadTwoFingerFromRightEdgeSwipeGesture -int 3
done
# Click pressure: Medium; Force Click and haptic feedback: ON
defaults write com.apple.AppleMultitouchTrackpad FirstClickThreshold -int 1
defaults write com.apple.AppleMultitouchTrackpad SecondClickThreshold -int 1
defaults write com.apple.AppleMultitouchTrackpad ForceSuppressed -bool false
defaults write com.apple.AppleMultitouchTrackpad ActuateDetents -bool true
defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool true
# [CUSTOM] Tap to click on the login screen and for every user (complements Clicking above)
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
# Trackpad tracking speed
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875
# Natural scrolling: ON
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool true
# [CUSTOM] Browsers: disable "swipe between pages" with two fingers (no accidental Back)
defaults write NSGlobalDomain AppleEnableSwipeNavigateWithScrolls -bool false

########################################
# Mouse  (System Settings → Mouse)
########################################
# [CUSTOM] Mouse tracking speed: maximum
defaults write NSGlobalDomain com.apple.mouse.scaling -float 3

########################################
# Keyboard  (System Settings → Keyboard)
########################################
# [CUSTOM] Keyboard navigation (Tab moves focus between all controls): ON
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2
# [CUSTOM] "Press 🌐/fn key to": Do Nothing
defaults write com.apple.HIToolbox AppleFnUsageType -int 0
# [CUSTOM] Text input: turn OFF auto-correct, auto-capitalize, double-space period,
#          smart quotes and smart dashes
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

########################################
# Appearance and windows
########################################
# [CUSTOM] Dark mode
defaults write NSGlobalDomain AppleInterfaceStyle -string Dark
# [CUSTOM] Double-clicking a window's title bar does not minimize it
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false
# Spring-loaded folders: ON, 0.5s delay
defaults write NSGlobalDomain com.apple.springing.enabled -bool true
defaults write NSGlobalDomain com.apple.springing.delay -float 0.5

########################################
# Desktop and Dock  (System Settings → Desktop & Dock)
########################################
# [CUSTOM] Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true
# [CUSTOM] Dock icon size: very small (16)
defaults write com.apple.dock tilesize -int 16
# Magnified size (magnification itself is off)
defaults write com.apple.dock largesize -int 128
# [CUSTOM] Minimize windows using the Scale effect
defaults write com.apple.dock mineffect -string scale
# [CUSTOM] Don't show suggested and recent apps in the Dock
defaults write com.apple.dock show-recents -bool false
# [CUSTOM] Don't animate opening applications
defaults write com.apple.dock launchanim -bool false
# [CUSTOM] Mission Control: don't rearrange Spaces automatically by most recent use
defaults write com.apple.dock mru-spaces -bool false
# [CUSTOM] Hot corners: bottom-right does nothing (the default is Quick Note)
defaults write com.apple.dock wvous-br-corner -int 1
defaults write com.apple.dock wvous-br-modifier -int 0
# Stage Manager: OFF
defaults write com.apple.WindowManager GloballyEnabled -bool false
# [CUSTOM] Don't show desktop items or widgets on the desktop
defaults write com.apple.WindowManager HideDesktop -bool true
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager AppWindowGroupingBehavior -int 1

########################################
# Finder  (Finder → Settings, and the View menu)
########################################
# [CUSTOM] Show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
# [CUSTOM] Show the path bar and status bar
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
# [CUSTOM] Default view: List
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
# [CUSTOM] Searches look in the current folder (not "This Mac")
defaults write com.apple.finder FXDefaultSearchScope -string SCcf
# [CUSTOM] Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true
# [CUSTOM] New Finder windows open your Home folder
defaults write com.apple.finder NewWindowTarget -string PfHm
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"
# [CUSTOM] Don't show hard disks, external disks or removable media on the desktop
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false
# [CUSTOM] Remove items from the Trash after 30 days
defaults write com.apple.finder FXRemoveOldTrashItems -bool true

########################################
# Menu bar, Siri and apps
########################################
# [CUSTOM] Menu bar clock: never show the date or the day of the week
defaults write com.apple.menuextra.clock ShowDate -int 2
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool false
# [CUSTOM] Siri: disabled, and hidden from the menu bar
defaults write com.apple.assistant.support "Assistant Enabled" -bool false
defaults write com.apple.Siri StatusMenuVisible -bool false
# [CUSTOM] Activity Monitor: show all processes
defaults write com.apple.ActivityMonitor ShowCategory -int 100

########################################
# Restart affected processes
########################################
killall Dock Finder SystemUIServer cfprefsd 2>/dev/null || true

########################################
echo "Done. Log out and back in to fully apply the trackpad and keyboard settings."
