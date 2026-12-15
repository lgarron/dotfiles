#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# Remove `rust` from Homebrew (used to build formulas) in order to save gigabytes. We still have `rustup`, if installed above.
brew uninstall --ignore-dependencies rust
brew cleanup --scrub --prune=all
rm -rf (brew --cache)

git switch --force-create main
# Try to reset `exported/HandBrake/HandBrake config parent folder`.
git checkout .

if not set -ql _flag_minimal
else
    jj abandon "~ ::@"
    jj op abandon ..@-
    jj util gc --expire=now
    git reflog expire --expire=now --all
    git gc --prune=now
end

rm -f -- $HOME/.bashrc $HOME/.profile
rm -rf -- $HOME/.cache/
