#!/usr/bin/env bash

set -euo pipefail

export XDG_CACHE_HOME=$HOME/.cache
export XDG_CONFIG_HOME=$HOME/.config
export XDG_DATA_HOME=$HOME/.local/share
export XDG_STATE_HOME=$HOME/.local/state

export PATH=/home/linuxbrew/.linuxbrew/bin:$PATH

"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap1-curl.bash" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap2-homebrew.bash" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap3-fish.bash" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap4-rust.fish" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap5-rust.fish" "$@"
