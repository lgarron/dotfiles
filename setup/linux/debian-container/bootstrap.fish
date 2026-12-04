#!/usr/bin/env -S fish --no-config --

argparse minimal interactive -- $argv

echo "Setting up in host: "(hostname)

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

# `brew install` supports `--yes`/`--no-ask`, but `brew bundle` doesn't.
set BREW env HOMEBREW_NO_ASK=1 brew

set -l CONTAINER_NAME lgarron-debian

rm -f ~/.config/fish/config.fish
if set -ql _flag_minimal
    ln -s \
        "$DOTFILES_ROOT/fish/.config/fish/config.fish" \
        "$HOME/.config/fish/config.fish"
    set CONTAINER_NAME $CONTAINER_NAME"-minimal"
else
    $BREW install --yes bun make
    env DEBIAN_FRONTEND=noninteractive make linux

    # `jj`
    $BREW install --yes jj
    jj --repository "$DOTFILES_ROOT" root &>/dev/null || jj git init "$DOTFILES_ROOT"

    # `node`
    $BREW install --yes node

    # Rust
    export CARGO_HOME=$XDG_DATA_HOME/cargo
    export RUSTUP_HOME=$XDG_DATA_HOME/rustup
    # @fish-lsp-disable-next-line 7001
    apt install --yes build-essential
    curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
        --yes \
        --default-toolchain stable \
        --profile minimal \
        --no-modify-path

    $BREW tap lgarron/lgarron
    $BREW install --HEAD \
        lgarron/lgarron/mak \
        lgarron/lgarron/repo

    $BREW trust lgarron/lgarron
    $BREW bundle --file=./setup/Brewfiles/commandline-bootstrap.txt
    $BREW bundle --file=./setup/Brewfiles/commandline-core.txt
    $BREW bundle --file=./setup/Brewfiles/commandline-bulk.txt
end

brew cleanup --prune=0

echo ----------------------------
if set -ql _flag_interactive
    echo 'Entering a `fish` shell. Press Ctrl-D to exit it, and re-enter using:'
    echo ''
    echo '    /home/linuxbrew/.linuxbrew/bin/fish'
    echo ''
    printf '\a' && sleep 0.25 && printf '\a' # bell (since there's a bell earlier, might as well have a finish bell)
    /home/linuxbrew/.linuxbrew/bin/fish --login
else
    echo Done
    echo ''
    echo 'Commit a snapshot using:'
    echo ''
    echo " container commit "(hostname)" $CONTAINER_NAME:latest"
    echo " container image save --output ~/Downloads/$CONTAINER_NAME."dotfiles@(git rev-parse HEAD | head -c 12)".tar $CONTAINER_NAME:latest"
    echo ''
end
