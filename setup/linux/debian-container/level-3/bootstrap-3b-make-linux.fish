#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# `brew install` supports `--no-ask`, but `brew bundle` doesn't.
set BREW env HOMEBREW_NO_ASK=1 brew

set FISH_CONFIG_DEFAULT_LOCATION "$HOME/.config/fish/config.fish"

rm -f $FISH_CONFIG_DEFAULT_LOCATION
if set -ql _flag_minimal
    mkdir -p (dirname $FISH_CONFIG_DEFAULT_LOCATION)
    ln -s \
        "$DOTFILES_ROOT/dotfiles/fish/.config/fish/config.fish" \
        $FISH_CONFIG_DEFAULT_LOCATION
else
    $BREW install --no-ask bun make
    env DEBIAN_FRONTEND=noninteractive make linux || exit 1
end
