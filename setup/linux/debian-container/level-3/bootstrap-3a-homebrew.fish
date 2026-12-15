#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# `brew install` supports --no-ask`, but `brew bundle` doesn't.
set BREW env HOMEBREW_NO_ASK=1 brew

# `ping`
# @fish-lsp-disable-next-line 7001
apt install --yes iputils-ping

if not set -ql _flag_minimal
    # `make`
    $BREW install --no-ask bun make

    # `jj`
    $BREW install --no-ask jj
    jj --repository "$DOTFILES_ROOT" root &>/dev/null || jj git init "$DOTFILES_ROOT" || exit 1

    # `node`
    $BREW install --no-ask node

    $BREW trust lgarron/lgarron || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bootstrap.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-core.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bulk.txt || exit 1
end
