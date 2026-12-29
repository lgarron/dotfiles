.PHONY: linux-setup
linux-setup: \
	fish \
	linux-fish-default-shell \
	jj \
	ripgrep \
	zellij

.PHONY: linux-fish-default-shell
linux-fish-default-shell:
	command -v fish || apt install --yes fish || sudo apt install --yes fish
	getent passwd ${USER} | grep fish || chsh -s "`command -v fish`"
