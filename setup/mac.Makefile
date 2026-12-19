# Bootstrap

BREWFILE_FOLDER = ./setup/Brewfiles
MAC_ADD_SHORTCUT = ./setup/scripts/mac-add-shortcut.fish
MAC_SYSTEM_DEFAULTS = ./setup/scripts/mac-system-defaults.fish
MAC_APP_DEFAULTS = ./setup/scripts/mac-app-defaults.fish

# `brew install` supports `--yes`/`--no-ask`, but `brew bundle` doesn't.
BREW = env HOMEBREW_NO_ASK=1 brew

# Main Installations

.PHONY: mac-setup
mac-setup: \
	mac-homebrew \
	mac-setup-sudo \
	mac-system-defaults \
	mac-keyboard-shortcuts \
	mac-file-defaults \
	commandline-core \
	mac-commandline-core \
	mac-setup-touch-id-sudo-config \
	mac-apps-core \
	mac-app-store-apps-core

# Frontload `sudo` operations to avoid 
.PHONY: mac-setup-sudo
mac-setup-sudo: \
	mac-homebrew \
	commandline-bootstrap \
	mac-setup-homebrew-trusted-taps \
	mac-commandline-bootstrap \
	mac-fish-default-shell \
	prefer-wired-over-wireless-for-SMB \
	mac-disable-emoji-suggestions \
	mac-set-finder-sidebar \
	mac-dock-setup

.PHONY: mac-setup-bulk
mac-setup-bulk: \
	mac-apps-bulk-with-workarounds \
	mac-commandline-bulk \
	mac-setup-homebrew-lgarron-lgarron \
	mac-app-store-apps-bulk \
	mac-dock-setup \
	mac-commandline-requiring-xcode \
	mac-setup-builtin-display-auto-brightness

.PHONY: mac-setup-maestral
mac-setup-maestral:
	${BREW} install --cask maestral

# TODO: Use installation path instead of .PHONY?
.PHONY: mac-homebrew
mac-homebrew:
	./setup/scripts/install-homebrew.bash

# Definitions

.PHONY: mac-fish-default-shell
mac-fish-default-shell: commandline-core
	cat /etc/shells | grep "`command -v fish`" > /dev/null || echo "`command -v fish`" | sudo tee -a /etc/shells
	dscl . -read /Users/${USER} UserShell | grep "fish$$" || chsh -s "`command -v fish`"

.PHONY: mac-system-defaults
mac-system-defaults:
	${MAC_SYSTEM_DEFAULTS}

.PHONY: mac-app-defaults
mac-app-defaults:
	${MAC_APP_DEFAULTS}

.PHONY: mac-set-finder-sidebar
mac-set-finder-sidebar: setup
	./setup/scripts/mac-set-finder-sidebar.ts

.PHONY: mac-keyboard-shortcuts
mac-keyboard-shortcuts:
	bun run -- \
		'./setup/mac-app-shortcuts/main.ts' \
		'setup/mac-app-shortcuts/mac-app-shortcuts.json'

.PHONY: mac-file-defaults
mac-file-defaults:
	which duti || ${BREW} install duti

	# File formats
	# Note: this now shows a lot of prompts.

	duti -s com.sindresorhus.Velja public.url all
	duti -s com.google.Chrome public.svg-image all
	duti -s com.sindresorhus.Velja http all || echo 🤷 # TODO
	# Note: it seems that the handler for `.html` files cannot be set separately from the default browser.
	duti -s com.sindresorhus.Velja public.html all || echo 🤷 # TODO
	duti -s com.sindresorhus.Velja https all \
		|| echo -e "\n\nCannot set HTML handler at install time. Run later or right-click an HTML file in Finder to set as default.\n\n"

	# duti -s com.microsoft.vscode public.data all # TODO
	duti -s com.microsoft.vscode public.plain-text all
	-duti -s com.microsoft.vscode net.daringfireball.markdown all \
		|| echo -e "\n\nCannot set HTML handler at install time. Run later or right-click an HTML file in Finder to set as default.\n\n"
	duti -s com.microsoft.vscode public.json all
	duti -s com.microsoft.vscode public.python-script all
	-duti -s com.microsoft.vscode public.xml all
	# TODO: public.source-code?
	duti -s com.microsoft.vscode public.c-source
	duti -s com.microsoft.vscode public.c-header
	duti -s com.microsoft.vscode public.c-plus-plus-source
	duti -s com.microsoft.vscode public.source-code
	duti -s com.microsoft.vscode public.com.netscape.javascript-source
	duti -s com.microsoft.vscode public.yaml
	duti -s com.microsoft.vscode org.rust-lang.rust
	duti -s com.microsoft.vscode org.rust-lang.source

	duti -s com.apple.quicktimeplayerx com.microsoft.waveform-audio all # `.wav`
	duti -s com.apple.quicktimeplayerx com.apple.m4v-video all
	duti -s com.apple.quicktimeplayerx com.apple.m4a-audio all
	duti -s com.apple.quicktimeplayerx public.mpeg-4 all # `.mp4`
	duti -s com.apple.quicktimeplayerx org.xiph.flac all
	duti -s com.apple.quicktimeplayerx public.mp3 all

	duti -s org.videolan.vlc public.playlist
	duti -s org.videolan.vlc public.m3u-playlist
	
	duti -s com.bambulab.bambu-studio com.bambulab.3mf
	duti -s com.bambulab.bambu-studio com.preview3mf.3mf-file
	duti -s com.bambulab.bambu-studio com.orcaslicer.3mf

	# https://github.com/moretension/duti/issues/29
	duti -s com.google.Chrome org.ietf.mhtml all \
		|| echo -e "\n\nCannot set HTML handler at install time. Run later or right-click an HTML file in Finder to set as default.\n\n"

.PHONY: mac-setup-homebrew-trusted-taps
mac-setup-homebrew-trusted-taps:
	${BREW} bundle --verbose --file=${BREWFILE_FOLDER}/trusted-taps.txt

BREWFILE_TARGETS = \
	mac-app-store-apps-core \
	mac-apps-core \
	mac-apps-server \
	commandline-bootstrap mac-commandline-bootstrap \
	commandline-core mac-commandline-core \
	commandline-bulk mac-commandline-bulk \
	mac-commandline-requiring-xcode

.PHONY: $(BREWFILE_TARGETS)
$(BREWFILE_TARGETS): mac-setup-homebrew-trusted-taps
	${BREW} bundle --verbose --file=${BREWFILE_FOLDER}/$@.txt

BREWFILE_APPS_TARGETS = \
	mac-app-store-apps-bulk \
	mac-apps-bulk

.PHONY: $(BREWFILE_APPS_TARGETS)
$(BREWFILE_APPS_TARGETS): mac-setup-homebrew-trusted-taps
	${BREW} bundle --verbose --file=${BREWFILE_FOLDER}/$@.txt
	make mac-app-defaults # Easiest way to ensure these get written.
	qlmanage -r
	pkill quicklook

.PHONY: mac-apps-bulk-with-workarounds
mac-apps-bulk-with-workarounds: mac-apps-bulk mac-apps-bulk-workarounds

.PHONY: mac-apps-bulk-workarounds
mac-apps-bulk-workarounds:
	test -e /usr/local/bin/tailscale || sudo ln -s /Applications/Tailscale.app/Contents/MacOS/Tailscale /usr/local/bin/tailscale # TODO place this into the `sudo` setup.
	mkdir -p ~/.config/fish/completions/
	echo "# Workaround for: https://github.com/Homebrew/homebrew-cask/pull/223049" > ~/.config/fish/completions/tailscale.fish
	echo "" >> ~/.config/fish/completions/tailscale.fish
	tailscale completion fish >> ~/.config/fish/completions/tailscale.fish || /Applications/Tailscale.app/Contents/MacOS/Tailscale completion fish >> ~/.config/fish/completions/tailscale.fish || echo 🤷 # TODO: hangs if the Tailscale system extension hasn't been installed (!)

.PHONY: mac-setup-homebrew-lgarron-lgarron
.PHONY: mac-setup-homebrew-lgarron-lgarron
mac-setup-homebrew-lgarron-lgarron: setup-npm-packages
	./setup/scripts/mac-homebrew-install-all-lgarron-lgarron.ts

.PHONY: mac-setup-homebrew-lgarron-lgarron-reinstall
mac-setup-homebrew-lgarron-lgarron-reinstall: setup-npm-packages
	./setup/scripts/mac-homebrew-install-all-lgarron-lgarron.ts --reinstall

.PHONY: mac-setup-touch-id-sudo-config
mac-setup-touch-id-sudo-config:
	${BREW} install --HEAD lgarron/lgarron/touch-id-sudo-config
	touch-id-sudo-config enable

# Dock

.PHONY: mac-dock-setup
mac-dock-setup:
	defaults write com.apple.dock persistent-apps -array "{}"

	test -d "/Applications/Toggle Screen Sharing Resolution.app/" && ./setup/scripts/mac-dock-add-app.fish "/Applications/Toggle Screen Sharing Resolution.app" || echo "Skipping…"
	./setup/scripts/mac-dock-add-app.fish "/System/Applications/Utilities/Activity Monitor.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Quicksilver.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Visual Studio Code.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Google Chrome.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Obsidian.app"
	test -d "/Applications/Linear.app/" && ./setup/scripts/mac-dock-add-app.fish "/Applications/Linear.app" || echo "Skipping…"

	defaults write com.apple.dock persistent-apps -array-add '{"tile-type"="spacer-tile";}'

	./setup/scripts/mac-dock-add-app.fish "/Applications/Slack.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Discord.app"

	defaults write com.apple.dock persistent-apps -array-add '{"tile-type"="spacer-tile";}'

	killall Dock


.PHONY: mac-dock-setup-pythagoras-extras
mac-dock-setup-pythagoras-extras:

	./setup/scripts/mac-dock-add-app.fish "/Applications/Adobe Lightroom.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Arq.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Syncthing.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Dropbox.app"
	./setup/scripts/mac-dock-add-app.fish "/System/Applications/Mail.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/Google Drive.app"
	./setup/scripts/mac-dock-add-app.fish "/Applications/OneDrive.app"

	defaults write com.apple.dock persistent-apps -array-add '{"tile-type"="spacer-tile";}'

	killall Dock

# Misc

.PHONY: prefer-wired-over-wireless-for-SMB
prefer-wired-over-wireless-for-SMB:
	# TODO: turn this into a config script with auto `sudo`.
	cat /etc/nsmb.conf | grep "mc_prefer_wired=yes" || echo "[default]\nmc_prefer_wired=yes" | sudo tee -a /etc/nsmb.conf # https://support.apple.com/en-us/102010

# This is separate from `defaults` because it's `sudo`.
# https://www.reddit.com/r/MacOS/comments/16wzdk9/is_there_a_way_to_turn_off_the_new_emoji/
# https://mastodon.social/@stroughtonsmith/112216657091717306
# TODO: may require a reboot?
.PHONY: mac-disable-emoji-suggestions
mac-disable-emoji-suggestions:
	# The first command exits successfully if the value is already set correctly. This prevents the `sudo` prompt unless needed.
	defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist emoji_enhancements -dict-add Enabled -bool NO || \
		sudo defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist emoji_enhancements -dict-add Enabled -bool NO

.PHONY: watch-for-plist-changes
watch-for-plist-changes:
	command -v plistwatch || go install github.com/catilac/plistwatch@latest
	plistwatch | grep -v "ContextStoreAgent"

.PHONY:
mac-setup-builtin-display-auto-brightness: mac-commandline-requiring-xcode
	@echo "Note: configuring the built-in display auto brightness requires the built-in display to be currently connected."
	betterdisplaycli set --name="Built-in Display" --autoBrightness=off || echo "TODO"
