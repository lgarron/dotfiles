FROM debian:latest

ARG DOTFILES_REF="main"
ARG VARIANT="--default"

# TODO: support creating from mounted dir.

RUN apt update && apt install --yes git
RUN git clone https://github.com/lgarron/dotfiles ~/Code/git/github.com/lgarron/dotfiles
RUN cd ~/Code/git/github.com/lgarron/dotfiles && git fetch && git checkout $DOTFILES_REF
RUN ~/Code/git/github.com/lgarron/dotfiles/setup/linux/debian-container/bootstrap.bash $VARIANT

ENV PATH="/opt/mytool/bin:${PATH}"

ENTRYPOINT ["/home/linuxbrew/.linuxbrew/bin/fish", "--login"]
