#!/usr/bin/env -S fish --no-config --

# TODO: make the entire script idempotent?

set --local DOTFILES_ROOT (dirname (dirname (dirname (dirname (status current-filename)))))
cd "$DOTFILES_ROOT" || exit 1

echo "$HOME/.local/share/binaries/linux-x64/fish" >~/.bashrc

make setup

if set -q CODESPACES
    rm -rf \
        "$HOME/.config/fish/config.fish"
end

make linux

sudo add-shell "$HOME/.local/share/binaries/linux-x64/fish"
sudo chsh (id -un) --shell "$HOME/.local/share/binaries/linux-x64/fish"

"$HOME/.local/share/binaries/linux-x64/fish" --command 'history append "jj git init --colocate ."'
