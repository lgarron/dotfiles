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
    --build-arg LEVEL_1_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-1/) \
    --build-arg LEVEL_2_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-2/) \
    --build-arg LEVEL_3A_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-3/bootstrap-3a*.fish) \
    --build-arg LEVEL_3B_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-3/bootstrap-3b*.fish) \
    --build-arg LEVEL_3C_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-3/bootstrap-3c*.fish) \
    --build-arg LEVEL_3D_REF=(jj log --limit 1 -r "::here" --no-graph -T "commit_id" setup/linux/debian-container/level-3/bootstrap-3d*.fish) \
    --build-arg VARIANT=$VARIANT \
    --file setup/linux/debian-container/Dockerfile || exit 1
printf "Running:
%s
" "$BUILD_COMMAND"
$BUILD_COMMAND
