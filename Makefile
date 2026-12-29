LSTOW = bun run -- ./scripts/system/lstow.ts

.PHONY: auto
auto:
	make "$$(hostname -s | tr '[:upper:]' '[:lower:]')"

########

.PHONY: common
common: \
	fish \
	git \
	jj \
	ripgrep \
	set-dotfiles-repo-email \
	xdg-basedir-workarounds \
	yt-dlp \
	zellij \
	bun

.PHONY: mac-common
mac-common: \
	mac-setup-sudo \
	mac-common-dotfiles \
	mac-setup \
	mac-setup-bulk \
	final-cut-pro \
	setup

.PHONY: mac-laptop
mac-laptop: \
	mac-setup-maestral

.PHONY: mac-common-dotfiles
mac-common-dotfiles: \
	common \
	mac-text-encoding \
	compressor \
	final-cut-pro \
	karabiner \
	lglogin \
	minecraft \
	naughty-list \
	niceplz \
	quicksilver \
	sd-card-backup \
	vscode \
	vscode-settings-macos

.PHONY: germain
germain: \
	mac-common \
	mac-laptop \
	rustup

.PHONY: pythagoras
pythagoras: \
	mac-common \
	mac-dock-setup-pythagoras-extras \
	mac-apps-server \
	pythagoras-screenshots-macos \
	rustup \
	hushlogin # for SSH

.PHONY: hippasus
hippasus: \
	mac-common \
	rustup \
	hushlogin # for SSH

.PHONY: linux
linux: \
	common

# Sourcing symlinked `.fish` files doesn't seem to work on Dreamhost, so we have to copy all the files we want `fish` to use. 😕
.PHONY: dreamhost
dreamhost: common
	printf "%s/.local/share/binaries/linux-x64/fish" ${HOME} > ~/.bash_profile
	echo "exit" >> ~/.bash_profile

########

PACKAGES  =
PACKAGES += bun
PACKAGES += compressor
PACKAGES += fish
PACKAGES += git
PACKAGES += hushlogin
PACKAGES += jj
PACKAGES += karabiner
PACKAGES += mac-text-encoding
PACKAGES += minecraft
PACKAGES += naughty-list
PACKAGES += niceplz
PACKAGES += povray
PACKAGES += quicksilver
PACKAGES += ripgrep
PACKAGES += sd-card-backup
PACKAGES += vscode
PACKAGES += xdg-basedir-workarounds
PACKAGES += yt-dlp
PACKAGES += zellij

.PHONY: $(PACKAGES)
$(PACKAGES): setup-npm-packages
	${LSTOW} -- ./dotfiles/$@ ~/

PACKAGES_OVERWRITE  =
PACKAGES_OVERWRITE += final-cut-pro

.PHONY: $(PACKAGES_OVERWRITE)
$(PACKAGES_OVERWRITE):
	cp -R -- ./dotfiles-overwrite/$@/ ~/

.PHONY: reveal-path
reveal-path:
	/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f \
		./scripts/system/reveal-path/reveal-path.app/
	echo "Testing revealable path printing:"
	bun run -- 'scripts/system/reveal-path/printRevealablePath.ts' -- '/Users/lgarron/Code/git/github.com/lgarron/dotfiles'

fish: remove-existing-fish-config

# In theory, it should be possible to avoid the need for this. In practice, it's more reliable to do this.
.PHONY: remove-existing-fish-config
remove-existing-fish-config:
	rm -f ${HOME}/.config/fish/config.fish

# Daemons

.PHONY: lglogin
lglogin: setup-npm-packages
	${LSTOW} -- ./dotfiles/$@ ~/
	launchctl print gui/501/net.garron.mac.lglogin > /dev/null 2> /dev/null || \
		launchctl bootstrap gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.lglogin.plist

.PHONY: lglogin-uninstall-daemon
lglogin-uninstall-daemon:
	launchctl print gui/501/net.garron.mac.lglogin > /dev/null 2> /dev/null && \
		launchctl bootout gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.lglogin.plist \
		|| echo "Already uninstalled"
	rm -f /Users/lgarron/Library/LaunchAgents/net.garron.mac.lglogin.plist

.PHONY: vscode-settings-macos
vscode-settings-macos: setup-npm-packages
	${LSTOW} -- ./dotfiles/$@ ~/
	mkdir -p "/Users/lgarron/.local/state/mirror-vscode-settings-macos/"
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.vscode-settings-macos > /dev/null 2> /dev/null || \
		launchctl bootstrap gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.vscode-settings-macos.plist

.PHONY: vscode-settings-macos-uninstall-daemon
vscode-settings-macos-uninstall-daemon:
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.vscode-settings-macos > /dev/null 2> /dev/null && \
		launchctl bootout gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.vscode-settings-macos.plist \
		|| echo "Already uninstalled"
	rm -f /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.vscode-settings-macos.plist

.PHONY: vscode-settings-copy-back
vscode-settings-copy-back:
	cp \
		"./mirrored/vscode-settings-macos/files/Library/Application Support/Code/User/settings.jsonc" \
		"/Users/lgarron/Library/Application Support/Code/User/settings.json"

.PHONY: obsidian-backup-macos
obsidian-backup-macos: setup-npm-packages
	${LSTOW} -- ./dotfiles/$@ ~/
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.obsidian-backup-macos > /dev/null 2> /dev/null || \
		launchctl bootstrap gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.obsidian-backup-macos.plist

.PHONY: obsidian-backup-macos-uninstall-daemon
obsidian-backup-macos-uninstall-daemon:
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.obsidian-backup-macos > /dev/null 2> /dev/null && \
		launchctl bootout gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.obsidian-backup-macos.plist \
		|| echo "Already uninstalled"
	rm -f /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.obsidian-backup-macos.plist

.PHONY: pythagoras-screenshots-macos
pythagoras-screenshots-macos: setup-npm-packages
	${LSTOW} -- ./dotfiles/$@ ~/
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.pythagoras-screenshots-macos > /dev/null 2> /dev/null || \
		launchctl bootstrap gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.pythagoras-screenshots-macos.plist

.PHONY: pythagoras-screenshots-macos-uninstall-daemon
pythagoras-screenshots-macos-uninstall-daemon:
	launchctl print gui/501/net.garron.mac.dotfiles.mirror.pythagoras-screenshots-macos > /dev/null 2> /dev/null && \
		launchctl bootout gui/$(shell id -u) /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.pythagoras-screenshots-macos.plist \
		|| echo "Already uninstalled"
	rm -f /Users/lgarron/Library/LaunchAgents/net.garron.mac.dotfiles.mirror.pythagoras-screenshots-macos.plist

########

include setup/linux.Makefile
include setup/mac.Makefile

########

# We match the convention from https://github.com/lgarron/Makefile-convention
.PHONY: setup
setup: setup-caveat setup-npm-packages setup-repo-jj

.PHONY: setup-caveat
setup-caveat:
	@echo "Note: \`make setup\` sets up the repo for development (installing dependencies) — it does not set up dotfiles themselves."

.PHONY: setup-npm-packages
setup-npm-packages:
	bun install --frozen-lockfile

.PHONY: setup-repo-jj
setup-repo-jj: jj
	jj root &>/dev/null || jj git init --colocate .

.PHONY: set-dotfiles-repo-email
set-dotfiles-repo-email:
	if test -d .git; \
	then \
		git config user.email "code@garron.net"; \
	fi
	if test -d .jj; \
	then \
		jj config set --repo user.name "Lucas Garron"; \
		jj config set --repo user.email code@garron.net; \
	fi
	# TODO: When do we need to run `jj describe --reset-author --no-edit`?

RM_RF = bun -e 'process.argv.slice(1).map(p => process.getBuiltinModule("node:fs").rmSync(p, {recursive: true, force: true, maxRetries: 5}))' --

# We match the convention from https://github.com/lgarron/Makefile-convention
.PHONY: clean
clean:
	@echo "Note: \`make clean\` cleans up the repo itself, it does not affect configured files."
	${RM_RF} -- ./.temp/

# We match the convention from https://github.com/lgarron/Makefile-convention
.PHONY: reset
reset: clean
	@echo "Note: \`make reset\` resets the repo itself, it does not affect configured files."
	${RM_RF} -- ./node_modules/ ./target/ ./scripts/swift/.build/

########

.PHONY: check
check: lint test

.PHONY: test
test: test-bun test-scripts test-scripts-non-ts test-scripts-node

.PHONY: test-scripts
test-scripts: setup-npm-packages
	ls -al ./scripts/debug
	bun run -- './repo-script/test-scripts.ts'

.PHONY: test-scripts-non-ts
test-scripts-non-ts: setup-npm-packages
	scripts/git/node_crunchule.fish --help

.PHONY: test-scripts-node
test-scripts-node:
	time node -- './scripts/video/hevcx.ts' --help || \
		node -- './scripts/video/hevcx.ts' --help

.PHONY: lint
lint: lint-ts-biome lint-ts-tsc check-for-duplicate-dependencies

.PHONY: lint-ts-biome
lint-ts-biome: setup-npm-packages
	bun x --no-install -- biome check

.PHONY: lint-ts-tsc
lint-ts-tsc: setup-npm-packages
	bun x --no-install -- tsc --project ./tsconfig.json

.PHONY: format
format: format-ts-biome

.PHONY: format-ts-biome
format-ts-biome: setup-npm-packages
	bun x --no-install -- biome check --write

.PHONY: test-bun
test-bun: setup
	bun test

.PHONY: check-for-duplicate-dependencies
check-for-duplicate-dependencies: setup
	# Note that this is known to produce false negatives (no dedupable version
	# detected, even when there are two versions of the same package that can be
	# trivially deduped).
	bun x --no-install -- dedupe --check

########

.PHONY: create-lgarron-debian
create-lgarron-debian: build-lgarron-debian save-lgarron-debian

.PHONY: build-lgarron-debian
build-lgarron-debian:
	./setup/linux/debian-container/create.fish

.PHONY: save-lgarron-debian
save-lgarron-debian:
	./setup/linux/debian-container/save.fish

.PHONY: create-lgarron-debian-minimal
create-lgarron-debian-minimal: build-lgarron-debian-minimal save-lgarron-debian-minimal

.PHONY: build-lgarron-debian-minimal
build-lgarron-debian-minimal:
	./setup/linux/debian-container/create.fish --minimal

.PHONY: save-lgarron-debian-minimal
save-lgarron-debian-minimal:
	./setup/linux/debian-container/save.fish --minimal

.PHONY: load-lgarron-debian-minimal-from-trenzalore
load-lgarron-debian-minimal-from-trenzalore:
	container system start --disable-kernel-install
	container image load --input /Volumes/Trenzalore/LGFS/Containers/lgarron-debian-minimal.dotfiles@*.tar

.PHONY: load-lgarron-debian-from-trenzalore
load-lgarron-debian-from-trenzalore:
	container system start --disable-kernel-install
	container image load --input /Volumes/Trenzalore/LGFS/Containers/lgarron-debian.dotfiles@*.tar

########

.PHONY: rustup
rustup:
	which /opt/homebrew/bin/rustup || \
		curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
			--yes \
			--default-toolchain stable \
			--profile minimal \
			--no-modify-path 
