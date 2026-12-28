#!/usr/bin/env -S fish --no-config --

set START_DATE (date)
mkdir -p "$HOME/.local/state/lglogin/"
echo "Start: $START_DATE" >$HOME/.local/state/lglogin/lastrun.log

# Caps Lock (0x39) -> Delete Key (0x2A)

# https://developer.apple.com/library/content/technotes/tn2450/_index.html
hidutil property --set '{"UserKeyMapping":[
        {"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x070000002A},
        {"HIDKeyboardModifierMappingSrc":0x700000049,"HIDKeyboardModifierMappingDst":0xFF00000003},
    ]}'

# Set XDG folders

launchctl setenv XDG_CACHE_HOME "$HOME/.cache"
launchctl setenv XDG_CONFIG_HOME "$HOME/.config"
launchctl setenv XDG_DATA_HOME "$HOME/.local/share"
launchctl setenv XDG_STATE_HOME "$HOME/.local/state"

# https://developer.apple.com/library/archive/technotes/tn2228/_index.html#//apple_ref/doc/uid/DTS40007991-CH1-SUBSECTION15
# This may already be set, but we do it just in case.
launchctl setenv __CF_USER_TEXT_ENCODING 0x0:0:0

# `GPG Keychain.app` requires this.
launchctl setenv GNUPGHOME $XDG_CONFIG_HOME/gnupg

mkdir -p $XDG_DATA_HOME/bash

# VSCode
# launchctl setenv VSCODE_EXTENSIONS "$XDG_DATA_HOME"/vscode/extensions

# `zsh`
set ZDOTDIR "$XDG_CONFIG_HOME"/zsh
mkdir -p $ZDOTDIR
launchctl setenv ZDOTDIR $ZDOTDIR

# Docker
launchctl setenv DOCKER_CONFIG "$XDG_CONFIG_HOME"/docker

# Python
launchctl setenv PYTHONSTARTUP $XDG_CONFIG_HOME/python/pythonrc
mkdir -p $XDG_DATA_HOME/python

# The Naughty List

naughty-list \
    || terminal-notifier -title "lglogin.fish" -message "\[$START_DATE] Naughty list sweep failed: "(naughty-list 2>&1 1>/dev/null) \
    || echo welp

# niceplz

niceplz --sudo

# pcaffeinate

$HOME/Code/git/github.com/lgarron/dotfiles/scripts/system/pcaffeinate.ts --disown -- Trackmania

# It seems Homebrew automatically links these when building formulas, even if `rust` is purely used as a build-only dependency. We have to clean up after the fact.
if command -qs /opt/homebrew/bin/cargo
    brew unlink rust rustup || true
end

# Delete Bambu Studio logs

# The logs can
#
# - take up gigabytes and gigabytes, and
# - are encrypted to prevent us from looking at them,
#
# which is a level of combined neglect and hostility I do not accept.
#
# Maybe some day we can avoid the need for such a harsh workaround: https://github.com/bambulab/BambuStudio/issues/9845
# But for now deletion seems to be the only option.
pgrep BambuStudio || rm -rf "/Users/lgarron/Library/Application Support/BambuStudio/log/"

# Allows us to check when the script was last run.

launchctl setenv LAST_LGLOGIN_FISH (date)
echo "End: "(date) >>$HOME/.local/state/lglogin/lastrun.log
