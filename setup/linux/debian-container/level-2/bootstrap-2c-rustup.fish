#!/usr/bin/env -S fish --no-config --

# `--default` exists so that every configuration has a flag.
# @fish-lsp-disable-next-line
argparse default minimal -- $argv

if not set -ql _flag_minimal
    set -x CARGO_HOME $XDG_DATA_HOME/cargo
    set -x RUSTUP_HOME $XDG_DATA_HOME/rustup

    # Rust
    # @fish-lsp-disable-next-line 7001
    apt install --yes build-essential || exit 1
    curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
        --yes \
        --default-toolchain stable \
        --profile minimal \
        --no-modify-path || exit 1
end
