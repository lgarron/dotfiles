#!/usr/bin/env bash

set -euo pipefail

export XDG_CACHE_HOME=$HOME/.cache
export XDG_CONFIG_HOME=$HOME/.config
export XDG_DATA_HOME=$HOME/.local/share
export XDG_STATE_HOME=$HOME/.local/state

export CARGO_HOME=$XDG_DATA_HOME/cargo
export RUSTUP_HOME=$XDG_DATA_HOME/rustup

export PATH=/home/linuxbrew/.linuxbrew/bin:$PATH

"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1a-curl.bash"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1b-homebrew.bash"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1c-fish.bash"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2a-rustup.fish" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2b-rust-homebrew.fish" "$@"
"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-3/bootstrap-3.fish" "$@"
