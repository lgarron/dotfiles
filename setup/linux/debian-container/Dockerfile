FROM debian:latest

env XDG_CACHE_HOME="/home/.cache"
env XDG_CONFIG_HOME="/home/.config"
env XDG_DATA_HOME="/home/.local/share"
env XDG_STATE_HOME="/home/.local/state"

ENV PATH="/home/linuxbrew/.linuxbrew/bin:${PATH}"

RUN apt update && apt install --yes git
# TODO: support creating from mounted dir?
RUN git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
# Do the heavy lifting in the more cacheable part, under the assumption that these scripts don't change much.
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap1-curl.bash
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap2-homebrew.bash
RUN bash ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap3-fish.bash
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap4-rust.fish

ARG DOTFILES_REF="main"
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $DOTFILES_REF
ARG VARIANT="--default"
RUN /home/linuxbrew/.linuxbrew/bin/fish ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap5.fish $VARIANT

CMD ["/home/linuxbrew/.linuxbrew/bin/fish", "--login", "--init-command", "source /root/Code/git/github.com/lgarron/dotfiles/fish/config.fish"]
