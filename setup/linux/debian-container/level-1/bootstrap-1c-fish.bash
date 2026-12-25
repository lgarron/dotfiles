#!/usr/bin/env bash

set -euo pipefail

# WARNING: this file is run by the container build before `dotfiles` is updated to the latest hash.

# Install up-to-date `fish`
brew install --no-ask fish
echo /home/linuxbrew/.linuxbrew/bin/fish >> /etc/shells
chsh -s /home/linuxbrew/.linuxbrew/bin/fish
