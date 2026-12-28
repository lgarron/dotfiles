FROM debian:latest

env XDG_CACHE_HOME="/root/.cache"
env XDG_CONFIG_HOME="/root/.config"
env XDG_DATA_HOME="/root/.local/share"
env XDG_STATE_HOME="/root/.local/state"

env CARGO_HOME="/root/cargo"
env RUSTUP_HOME="/root/rustup"

ENV PATH="/home/linuxbrew/.linuxbrew/bin:/usr/local/bin:/usr/sbin:/usr/bin"

RUN apt update && apt install --yes git
# TODO: support creating from mounted dir?
RUN git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles

ARG LEVEL_1_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $LEVEL_1_REF
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1a-curl.bash
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1b-homebrew.bash
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-1/bootstrap-1c-fish.bash

ARG LEVEL_2_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $LEVEL_2_REF
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2a-linux-core.fish
ARG VARIANT="--default"
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2b-rust-homebrew.fish $VARIANT
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2c-rustup.fish $VARIANT
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-2/bootstrap-2d-clang.fish $VARIANT

ARG LEVEL_3A_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $LEVEL_3A_REF
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-3/bootstrap-3a-homebrew.fish $VARIANT
ARG LEVEL_3B_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $LEVEL_3B_REF
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-3/bootstrap-3b-make-linux.fish $VARIANT
ARG FINAL_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $FINAL_REF
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-3/bootstrap-3c-cleanup.fish $VARIANT
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/level-3/bootstrap-3d-greeting.fish $VARIANT

CMD ["fish"]
