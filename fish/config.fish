# `config.fish`

# Setup

# Only load the config if we're a TTY.
# This prevents `protocol error: bad line length character` in git.
if not status is-interactive
    exit 0
end

set fish_complete_path $HOME/Code/git/github.com/lgarron/dotfiles/fish/completions/ $fish_complete_path
set fish_function_path $HOME/Code/git/github.com/lgarron/dotfiles/fish/functions/*/ $fish_function_path

# Path

source $HOME/Code/git/github.com/lgarron/dotfiles/fish/init/universal/path.fish

# `$DOTFILES_FOLDER`

# TODO: check against `realpath` of the current file?
set -x DOTFILES_FOLDER "$HOME/Code/git/github.com/lgarron/dotfiles"
if [ "$CODESPACES" = true ]
    set DOTFILES_FOLDER "/workspaces/.codespaces/.persistedshare/dotfiles"
end

# Loading

if [ "$_FISH_MANUAL_RELOAD" = true ]
    echo "🐟🔄 Resetting all abbreviations."
    echo ""
    abbr --erase (abbr --list)

    echo "🐟🔄 Reloading "(set_color --bold)"fish"(set_color normal)" files."
    echo "↪ 🐟 "(status current-filename)
end

function _load_or_fail_dotfile_import
    set -l file $DOTFILES_FOLDER/fish/init/$argv[1].fish
    if [ "$_FISH_MANUAL_RELOAD" = true ]
        echo "  ↪ 🐟 ./init/$argv[1].fish"
    end
    source $file
end

# Imports

_load_or_fail_dotfile_import universal/xdg-basedir-workarounds

_load_or_fail_dotfile_import interactive/abbreviations
_load_or_fail_dotfile_import interactive/bindings
_load_or_fail_dotfile_import interactive/git
_load_or_fail_dotfile_import interactive/jj
_load_or_fail_dotfile_import interactive/dev
_load_or_fail_dotfile_import interactive/commandline

## Protfiles

set -l CONFIG_DYNAMIC $HOME/.config/fish/config.dynamic.fish
if test -f $CONFIG_DYNAMIC
    if [ "$_FISH_MANUAL_RELOAD" = true ]
        echo "  ↪ 🐠 $CONFIG_DYNAMIC"
    end
    source $CONFIG_DYNAMIC
end

### Abbrevation definition helpers

### Editors

if command -qs code
    # TODO: https://github.com/microsoft/vscode/issues/139634
    set -xg VISUAL (command -v code)" --wait --"
    set -xg EDITOR (command -v code)" --wait --"
else
    # Resetting the var seems to be necessary for errorless idempotency on some systems.
    set -e EDITOR
    set -xg EDITOR nano
end

# Theme

# Restore blue color for commands.
set -g fish_color_command blue --bold

# Cleanup

# From now on, reloads of this file are considered "manual".
set _FISH_MANUAL_RELOAD true
