#!/usr/bin/env -S bash --

set -euo pipefail

# WARNING: this file is run by the container build before `dotfiles` is updated to the latest hash.

touch /run/.containerenv # https://github.com/orgs/Homebrew/discussions/2771#discussioncomment-16197693
env NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
