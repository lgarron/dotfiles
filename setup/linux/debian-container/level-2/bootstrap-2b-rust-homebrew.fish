#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

echo "Setting up in host: "(hostname)

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# `brew install` supports `--yes`/`--no-ask`, but `brew bundle` doesn't.
set BREW env HOMEBREW_NO_ASK=1 brew

set FISH_CONFIG_DEFAULT_LOCATION "$HOME/.config/fish/config.fish"

rm -f $FISH_CONFIG_DEFAULT_LOCATION
if not set -ql _flag_minimal
    $BREW trust lgarron/lgarron || exit 1
    $BREW install --HEAD \
        lgarron/lgarron/mak \
        lgarron/lgarron/repo || exit 1
end
