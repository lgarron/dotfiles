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

# `ping`
# @fish-lsp-disable-next-line 7001
apt install --yes iputils-ping

rm -f $FISH_CONFIG_DEFAULT_LOCATION
if set -ql _flag_minimal
    mkdir -p (dirname $FISH_CONFIG_DEFAULT_LOCATION)
    ln -s \
        "$DOTFILES_ROOT/dotfiles/fish/.config/fish/config.fish" \
        $FISH_CONFIG_DEFAULT_LOCATION
else
    $BREW install --yes bun make
    env DEBIAN_FRONTEND=noninteractive make linux || exit 1

    # `jj`
    $BREW install --yes jj
    jj --repository "$DOTFILES_ROOT" root &>/dev/null || jj git init "$DOTFILES_ROOT" || exit 1

    # `node`
    $BREW install --yes node

    $BREW trust lgarron/lgarron || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bootstrap.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-core.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bulk.txt || exit 1
end

# Remove `rust` from Homebrew (used to build formulas) in order to save gigabytes. We still have `rustup`, if installed above.
brew uninstall --ignore-dependencies rust
brew cleanup --scrub --prune=all
rm -rf (brew --cache)

git switch --force-create main
# Try to reset `exported/HandBrake/HandBrake config parent folder`.
git checkout .

if set -ql _flag_minimal
    echo -n container-minimal >$HOME/.config/fish/greeting_type
else
    echo -n container >$HOME/.config/fish/greeting_type
    jj abandon "~ ::@"
    jj op abandon ..@-
    jj util gc --expire=now
    git reflog expire --expire=now --all
    git gc --prune=now
end

# TODO: validation/escaping?
function clickable_link
    set -l URL $argv[1]
    set -l TEXT $argv[2]
    printf '\033]8;;%s\007%s\033]8;;\007' $URL $TEXT
end

set DOTFILES_BUILT_FROM_HASH (git rev-parse HEAD)

echo "Build date: $(date "+%Y-%m-%dT%H-%M-%S") (unix time $(date "+%s"))
Built from dotfiles: $(clickable_link https://github.com/lgarron/dotfiles/commit/$DOTFILES_BUILT_FROM_HASH "$(printf "%s" $DOTFILES_BUILT_FROM_HASH | head -c 8)…")
" >$HOME/.config/fish/greeting_build_info.txt

env _FISH_MANUAL_RELOAD=true fish ~/Code/git/github.com/lgarron/dotfiles/fish/init/universal/path.fish

rm -f -- $HOME/.bashrc $HOME/.profile
rm -rf -- $HOME/.cache/
