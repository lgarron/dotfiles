#!/usr/bin/env -S fish --no-config --

argparse minimal interactive -- $argv

container system start --disable-kernel-install
set CONTAINER_ID (container create --cpus 4 --memory 8G debian:latest sleep infinity)

container start $CONTAINER_ID
container exec --interactive --tty $CONTAINER_ID /bin/bash -c "
apt update && apt install --yes git
git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap.bash $_flag_minimal $_flag_interactive
"
container stop $CONTAINER_ID

set -l CONTAINER_NAME lgarron-debian
if set -ql _flag_minimal
    set CONTAINER_NAME $CONTAINER_NAME"-minimal"
end
set OUTPUT_TAR ~/Downloads/$CONTAINER_NAME.dotfiles@(git rev-parse HEAD | head -c 12).tar

container commit $CONTAINER_ID $CONTAINER_NAME:latest
container image save --output $OUTPUT_TAR $CONTAINER_NAME:latest

read --prompt-str "Press enter to reveal in Finder: $OUTPUT_TAR
"
reveal-macos $OUTPUT_TAR
