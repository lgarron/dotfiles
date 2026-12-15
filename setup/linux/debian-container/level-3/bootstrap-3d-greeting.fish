#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

set --local DOTFILES_ROOT "$HOME/Code/git/github.com/lgarron/dotfiles"
cd "$DOTFILES_ROOT" || exit 1

if set -ql _flag_minimal
    echo -n container-minimal >$HOME/.config/fish/greeting_type
else
    echo -n container >$HOME/.config/fish/greeting_type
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
