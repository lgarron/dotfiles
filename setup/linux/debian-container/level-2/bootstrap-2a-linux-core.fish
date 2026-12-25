#!/usr/bin/env -S fish --no-config --

# @fish-lsp-disable-next-line 7001
apt update || exit 1

# @fish-lsp-disable-next-line 7001
apt install --yes build-essential || exit 1

# @fish-lsp-disable-next-line 7001
apt install --yes \
    nano \
    man-db || exit 1
