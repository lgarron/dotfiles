#!/usr/bin/env -S fish --no-co

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

# @fish-lsp-disable-next-line 7001
apt update || exit 1

# This is needed for Homebrew to build some formulas.
# @fish-lsp-disable-next-line 7001
apt install --yes build-essential || exit 1

if set -ql _flag_minimal
    # @fish-lsp-disable-next-line 7001
    apt install --yes \
        nano \
        man-db || exit 1
end
