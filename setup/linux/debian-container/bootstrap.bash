#!/usr/bin/env bash

export XDG_CACHE_HOME=$HOME/.cache
export XDG_CONFIG_HOME=$HOME/.config
export XDG_DATA_HOME=$HOME/.local/share
export XDG_STATE_HOME=$HOME/.local/state

export PATH=/home/linuxbrew/.linuxbrew/bin:$PATH

apt update && apt install --yes curl

touch /run/.containerenv # https://github.com/orgs/Homebrew/discussions/2771#discussioncomment-16197693
env NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install up-to-date `fish`
brew install --yes fish
echo /home/linuxbrew/.linuxbrew/bin/fish >> /etc/shells
chsh -s /home/linuxbrew/.linuxbrew/bin/fish

"$HOME/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap.fish" "$@"
