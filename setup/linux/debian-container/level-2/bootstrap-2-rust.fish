#!/usr/bin/env -S fish --no-config --

argparse default minimal -- $argv

if not set -ql _flag_minimal
    # Rust
    export CARGO_HOME=$XDG_DATA_HOME/cargo
    export RUSTUP_HOME=$XDG_DATA_HOME/rustup
    # @fish-lsp-disable-next-line 7001
    apt install --yes build-essential || exit 1
    curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
        --yes \
        --default-toolchain stable \
        --profile minimal \
        --no-modify-path || exit 1
end
