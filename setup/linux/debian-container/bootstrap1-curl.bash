#!/usr/bin/env bash

set -euo pipefail

# WARNING: this file is run by the container build before `dotfiles` is updated to the latest hash.

apt update && apt install --yes curl
