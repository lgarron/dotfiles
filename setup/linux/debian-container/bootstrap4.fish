#!/usr/bin/env -S fish --no-config --

argparse default minimal interactive -- $argv

echo "Setting up in host: "(hostname)

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# `brew install` supports `--yes`/`--no-ask`, but `brew bundle` doesn't.
set BREW env HOMEBREW_NO_ASK=1 brew

set FISH_CONFIG_DEFAULT_LOCATION "$HOME/.config/fish/config.fish"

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

    # # Rust
    # export CARGO_HOME=$XDG_DATA_HOME/cargo
    # export RUSTUP_HOME=$XDG_DATA_HOME/rustup
    # # @fish-lsp-disable-next-line 7001
    # apt install --yes build-essential || exit 1
    # curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
    #     --yes \
    #     --default-toolchain stable \
    #     --profile minimal \
    #     --no-modify-path || exit 1

    $BREW trust lgarron/lgarron || exit 1
    # $BREW install --HEAD \
    #     lgarron/lgarron/mak \
    #     lgarron/lgarron/repo || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bootstrap.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-core.txt || exit 1
    $BREW bundle --file=./setup/Brewfiles/commandline-bulk.txt || exit 1
end

brew cleanup --prune=0

# Try to reset `exported/HandBrake/HandBrake config parent folder`. Doesn't work across container runs.
# git reset --hard HEAD
git switch --force-create main

env _FISH_MANUAL_RELOAD=true fish ~/Code/git/github.com/lgarron/dotfiles/fish/init/universal/path.fish

rm -f -- $HOME/.bashrc $HOME/.profile
rm -rf -- $HOME/.cache/

echo ----------------------------
if set -ql _flag_interactive
    echo 'Entering a `fish` shell. Press Ctrl-D to exit it, and re-enter using:'
    echo ''
    echo '    /home/linuxbrew/.linuxbrew/bin/fish'
    echo ''
    printf '\a' && sleep 0.25 && printf '\a' # bell (since there's a bell earlier, might as well have a finish bell)
    /home/linuxbrew/.linuxbrew/bin/fish --login
end
