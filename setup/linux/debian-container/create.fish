#!/usr/bin/env -S fish --no-config --

argparse --strict-longopts progress= minimal no-cache -- $argv || exit 1

set BUILD_DEBUG_ARGS $_flag_no_cache
if set -ql _flag_progress
    set --append BUILD_DEBUG_ARGS --progress $_flag_progress
end

set --local VARIANT --default
set --local CONTAINER_TAG lgarron-debian
if set -ql _flag_minimal
    set CONTAINER_TAG $CONTAINER_TAG"-minimal"
    set VARIANT --minimal
end

container system start --disable-kernel-install || exit 1
set BUILD_COMMAND container build \
    $BUILD_DEBUG_ARGS \
    --tag $CONTAINER_TAG \
    --build-arg LEVEL_1_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-1) \
    --build-arg LEVEL_2_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-2) \
    --build-arg LEVEL_3_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id") \
    --build-arg VARIANT=$VARIANT \
    --file setup/linux/debian-container/Dockerfile || exit 1
printf "Running:
%s
" "$BUILD_COMMAND"
$BUILD_COMMAND

set OUTPUT_TAR ~/Downloads/$CONTAINER_TAG.dotfiles@gen(jj log -r 'first_ancestors(@)' --count)=(git rev-parse HEAD | head -c 12).tar

container image save --output $OUTPUT_TAR $CONTAINER_TAG:latest || exit 1

read --prompt-str "Press enter to reveal in Finder (Ctrl-C to cancel): $OUTPUT_TAR
" || exit 1
reveal-macos $OUTPUT_TAR
