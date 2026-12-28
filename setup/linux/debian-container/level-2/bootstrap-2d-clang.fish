#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

if not set -ql _flag_minimal
    # @fish-lsp-disable-next-line 7001
    apt install --yes clang || exit 1
end
