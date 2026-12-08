#!/usr/bin/env -S fish --no-config --

argparse --strict-longopts minimal -- $argv || exit 1

set --local CONTAINER_TAG lgarron-debian
if set -ql _flag_minimal
    set CONTAINER_TAG $CONTAINER_TAG"-minimal"
end

set OUTPUT_TAR ~/Downloads/$CONTAINER_TAG.dotfiles@gen(jj log -r 'first_ancestors(@)' --count)=(git rev-parse HEAD | head -c 12).tar

container image save --output $OUTPUT_TAR $CONTAINER_TAG:latest || exit 1

read --prompt-str "Press enter to reveal in Finder (Ctrl-C to cancel): $OUTPUT_TAR
" || exit 1
reveal-macos $OUTPUT_TAR
