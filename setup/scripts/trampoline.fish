#!/opt/homebrew/bin/fish --no-config --

set -gx _FISH_TRAMPOLINE true

source /Users/lgarron/Code/git/github.com/lgarron/dotfiles/fish/init/universal/path.fish
source /Users/lgarron/Code/git/github.com/lgarron/dotfiles/fish/init/universal/xdg-basedir-workarounds.fish

$argv
