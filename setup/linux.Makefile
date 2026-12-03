.PHONY: linux-setup
linux-setup: fish linux-fish-default-shell

.PHONY: linux-fish-default-shell
linux-fish-default-shell:
	apt install --yes fish || sudo apt install --yes fish
	chsh -s "`which fish`"
