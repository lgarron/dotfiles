## `Dotfiles`

# Reloads the fish config file. `rc` is chosen because the config file for
# other shells is often known as the `rc` file, and `rc` is easy to type.
abbr -a rc "source $HOME/.config/fish/config.fish"

abbr -a rcu "cd $DOTFILES_FOLDER && git pull && make fish && source $HOME/.config/fish/config.fish"
if [ "$CODESPACES" = true ]
    abbr -a rcuf "cd $DOTFILES_FOLDER && git fetch origin main && git abandon && git reset --hard origin/main && cd - && make fish && source $HOME/.config/fish/config.fish"
end
# `hostname -d` returns `dreamhost.com` for `iad1-shared-b8-17.dreamhost.com`.
if contains "dreamhost.com" ({command --search hostname &>/dev/null && hostname -d} || true)
    abbr -a rcu "git -C \"$DOTFILES_FOLDER\" pull && cd $DOTFILES_FOLDER && make dreamhost && source $HOME/.config/fish/config.fish"
    abbr -a rcuf "cd $DOTFILES_FOLDER && git fetch origin main && git abandon && git reset --hard origin/main && make dreamhost && cd - && source $HOME/.config/fish/config.fish"
end

abbr -a dff "cd $DOTFILES_FOLDER"

## Paths

abbr -a cdd cd-dir

abbr -a dlf "cd ~/Downloads"
abbr -a - "cd -"

_fish_abbreviate_binary_from_homebrew --lgarron o open-macos
_fish_abbreviate_binary_from_homebrew --lgarron r reveal-macos

## Programs and commands

abbr -a c "code --"
abbr -a xc "xargs code --"

abbr -a cs "command --search"
abbr -a csa "command --search --all"
abbr -a cv "# Try: cs"
abbr -a cva "# Try: csa"
abbr -a which "# Try: cs"
abbr -a ccv --set-cursor "code -- (command -v %)"

abbr -a date-iso-8601 "date \"+%Y-%m-%d\""

abbr -a md5 "openssl dgst -md5"
abbr -a sha1 "openssl dgst -sha1"
abbr -a sha256 "openssl dgst -sha256"
abbr -a sha512 "openssl dgst -sha512"

_fish_abbreviate_binary_from_homebrew zj zellij
abbr_subcommand zellij a attach
abbr_subcommand_arg zellij c --create attach
abbr -a za "zellij attach --create"

abbr -a lock-screen "pmset displaysleepnow # lock macOS screen"

## Arguments

abbr -a _hh_abbr --regex hh --position anywhere -- --help
abbr -a _vv_abbr --regex vv --position anywhere -- --version

_fish_abbreviate_binary_from_homebrew --lgarron hx hevcx
abbr -a hxh hevcx-HEAD
abbr_anyarg hevcx t --cache-in-temp-dir
abbr_anyarg hevcx n "--notify pushover"
abbr_anyarg hevcx c --crf
abbr_anyarg hevcx s --single-pass

abbr_anyarg fish p --private

## Search

functions -e f # Delete any old function
abbr -a f --set-cursor "find . -iname \"*%*\""

abbr -a rgnh "rg -S --no-heading"
set -g MY_CODE_FOLDERS \
    $HOME/Code/git/github.com/lgarron/ \
    $HOME/Code/git/github.com/cubing/ \
    $HOME/Code/git/codeberg.org/lgarron/ \
    $HOME/Code/git/codeberg.org/cubing/ \
    $HOME/Code/git/Pythagoras-ts.wyvern-climb.ts.net/
function abbr_rgc_fn
    echo "rg '%' \$MY_CODE_FOLDERS"
end

abbr -a rgc --position command --function abbr_rgc_fn --set-cursor

## SSH

_fish_abbreviate_binary s ssh
abbr -a sp "sshping -H"
abbr -a sshping "sshping -H"

for dns_connecting_command in ssh mosh sshping ping host iperf3
    # TODO: share abbreviation functions between these?
    abbr_anyarg $dns_connecting_command pl Pythagoras.lan
    abbr_anyarg $dns_connecting_command hl Hippasus.lan
    abbr_anyarg $dns_connecting_command sl Styx.lan
    abbr_anyarg $dns_connecting_command pw Pythagoras-ts.wyvern-climb.ts.net
    abbr_anyarg $dns_connecting_command hw Hippasus-ts.wyvern-climb.ts.net
    abbr_anyarg $dns_connecting_command sw Styx-ts.wyvern-climb.ts.net
    abbr_anyarg $dns_connecting_command g garron.net
end

abbr -a spl "ssh Pythagoras.lan"
abbr -a spw "Pythagoras-ts.wyvern-climb.ts.net"
abbr -a shl "ssh Hippasus.lan"
abbr -a shw "Hippasus-ts.wyvern-climb.ts.net"

for ip_connecting_command in ping
    # TODO: share abbreviation functions between these?
    abbr_anyarg $ip_connecting_command 1 1.1.1.1
    abbr_anyarg $ip_connecting_command 8 8.8.8.8
end

## Homebrew

_fish_abbreviate_binary w brew
abbr -a wi "brew install --no-ask"
abbr -a win "brew info"
abbr -a wih "brew install --no-ask --HEAD"
abbr -a wr "brew reinstall --no-ask"
abbr -a wu "# try: `wun` (brew uninstall) or `wup` (brew upgrade)"
abbr -a wun "brew uninstall"
abbr -a wup "brew upgrade --no-ask"
abbr -a ws "brew search"
abbr_subcommand brew i install
abbr_subcommand brew in info
abbr_subcommand_arg brew h --HEAD install
abbr_subcommand brew r reinstall
abbr_subcommand brew u "# try: `w un` (brew uninstall) or `w up` (brew upgrade)"
abbr_subcommand brew un uninstall
abbr_subcommand brew up upgrade
abbr_subcommand brew s search

# Expand `lgarron/lgarron` tap args.
function abbr_brew_l_fn
    _abbr_expand_anyarg brew l "--HEAD lgarron/lgarron/%" commit
end
abbr -a abbr_brew_l --regex l --position anywhere --function abbr_brew_l_fn --set-cursor
function abbr_brew_ll_fn
    _abbr_expand_anyarg brew ll "lgarron/lgarron/%" commit
end
abbr -a abbr_brew_ll --regex ll --position anywhere --function abbr_brew_ll_fn --set-cursor
function abbr_brew_cc_fn
    _abbr_expand_anyarg brew cc "cubing/cubing/%" commit
end
abbr -a abbr_brew_cc --regex cc --position anywhere --function abbr_brew_cc_fn --set-cursor
