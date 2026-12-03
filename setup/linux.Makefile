.PHONY: linux-setup
linux-setup: fish linux-fish-default-shell

.PHONY: linux-fish-default-shell
linux-fish-default-shell:
	apt-get install fish || sudo apt-get install fish
	chsh -s "`which fish`"
