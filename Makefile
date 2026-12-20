all: install

UNAME_S := $(shell uname -s)

DOTFILES_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
AGENT_SKILLS_DIR ?= $(HOME)/code/agent-skills
AGENT_SKILLS_TARGET ?= $(HOME)/.agents/skills
AGENT_INSTRUCTIONS_SOURCE ?= $(AGENT_SKILLS_DIR)/AGENTS.md
AGENT_INSTRUCTIONS_TARGETS ?= $(HOME)/.codex/AGENTS.md $(HOME)/.gemini/GEMINI.md

install: alacritty ghostty nvim tmux zellij mpv skills agents

skills:
	@[ -d "$(AGENT_SKILLS_DIR)" ] || { printf 'Clone agent-skills into %s first\n' "$(AGENT_SKILLS_DIR)" >&2; exit 1; }
	@mkdir -p "$(AGENT_SKILLS_TARGET)"
	@for skill in "$(AGENT_SKILLS_DIR)"/*; do \
		[ -f "$$skill/SKILL.md" ] || continue; \
		name=$${skill##*/}; \
		target="$(AGENT_SKILLS_TARGET)/$$name"; \
		if [ -L "$$target" ]; then \
			previous=$$(readlink "$$target"); \
			[ "$$previous" != "$$skill" ] || continue; \
			if [ "$$previous" = "$(DOTFILES_DIR)/skills/$$name" ]; then \
				rm "$$target" || exit 1; \
			else printf 'Refusing to replace existing skill: %s\n' "$$target" >&2; exit 1; fi; \
		fi; \
		if [ -e "$$target" ] || [ -L "$$target" ]; then \
			printf 'Refusing to replace existing skill: %s\n' "$$target" >&2; exit 1; \
		fi; \
		ln -s "$$skill" "$$target" || exit 1; \
	done

agents:
	@[ -f "$(AGENT_INSTRUCTIONS_SOURCE)" ] || { printf 'Missing agent instructions source: %s\n' "$(AGENT_INSTRUCTIONS_SOURCE)" >&2; exit 1; }
	@for target in $(AGENT_INSTRUCTIONS_TARGETS); do \
		mkdir -p "$$(dirname "$$target")" || exit 1; \
		if [ -L "$$target" ]; then \
			previous=$$(readlink "$$target"); \
			[ "$$previous" != "$(AGENT_INSTRUCTIONS_SOURCE)" ] || continue; \
			if [ "$$previous" = "$(AGENT_SKILLS_DIR)/codex/AGENTS.md" ]; then \
				rm "$$target" || exit 1; \
			else printf 'Refusing to replace existing instructions: %s\n' "$$target" >&2; exit 1; fi; \
		fi; \
		if [ -e "$$target" ] || [ -L "$$target" ]; then \
			printf 'Refusing to replace existing instructions: %s\n' "$$target" >&2; exit 1; \
		fi; \
		ln -s "$(AGENT_INSTRUCTIONS_SOURCE)" "$$target" || exit 1; \
	done

kitty:
	[ -d ~/.config/kitty/ ] || ln -s $(PWD)/kitty ~/.config/kitty

ghostty:
	mkdir -p ~/.config/ghostty
	[ -f ~/.config/ghostty/config ] || ln -s $(PWD)/ghostty/config ~/.config/ghostty/config

alacritty:
	mkdir -p ~/.config/alacritty
	[ -f ~/.config/alacritty/alacritty.toml ] || ln -s $(PWD)/alacritty.toml ~/.config/alacritty/alacritty.toml

nvim:
	mkdir -p ~/.config/
	[ -f ~/.config/nvim/ ] || ln -s $(PWD)/nvim ~/.config/nvim

tmux:
	# Use https://github.com/gpakosz/.tmux
	# [ -d ~/.tmux ] || git clone https://github.com/gpakosz/.tmux.git $(HOME)/.tmux
	# ln -s -f $(HOME)/.tmux/.tmux.conf $(HOME)/.tmux.conf
	# [ -f ~/.tmux.conf.local ] || ln -s $(PWD)/tmux.conf.local ~/.tmux.conf.local
	# Use Tmux Plugin Manager
	mkdir -p ~/.tmux/plugins
	[ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
	[ -f ~/.tmux.conf ] || ln -s $(PWD)/tmux.conf ~/.tmux.conf

zellij:
	mkdir -p ~/.config/zellij
	[ -f ~/.config/zellij/config.kdl ] || ln -s $(PWD)/zellij/config.kdl ~/.config/zellij/config.kdl

mpv:
	mkdir -p ~/.config/mpv/scripts ~/.config/mpv/script-opts
	[ -f ~/.config/mpv/mpv.conf ] || ln -s $(PWD)/mpv/mpv.conf ~/.config/mpv/mpv.conf
	[ -f ~/.config/mpv/scripts/auto-secondary-sub.lua ] || ln -s $(PWD)/mpv/scripts/auto-secondary-sub.lua ~/.config/mpv/scripts/auto-secondary-sub.lua
	[ -f ~/.config/mpv/input.conf ] || ln -s $(PWD)/mpv/input.conf ~/.config/mpv/input.conf
	[ -f ~/.config/mpv/script-opts/subs2srs.conf ] || ln -s $(PWD)/mpv/script-opts/subs2srs.conf ~/.config/mpv/script-opts/subs2srs.conf

fzf:
	[ -d ~/.fzf ] || (git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install --all)

karabiner:
	mkdir -p ~/.config/
	[ -f ~/.config/karabiner.edn ] || ln -s $(PWD)/karabiner.edn ~/.config/karabiner.edn

asdf:
	git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.8.1

pythonic:
	mkdir -p ~/.config/pypoetry
	[ -f ~/.config/pypoetry/config.toml ] || ln -s $(PWD)/pypoetry-config.toml ~/.config/pypoetry/config.toml
	[ -f ~/.config/pycodestyle ] || ln -s $(PWD)/pycodestyle ~/.config/pycodestyle

qtile:
	mkdir -p ~/.config/qtile
	ln -s $(PWD)/qtile/config.py    ~/.config/qtile/config.py
	[ -f ~/.config/qtile/autostart.sh ] || ln -s $(PWD)/qtile/autostart.sh ~/.config/qtile/autostart.sh

kmonad:
	sudo mkdir -p /etc/kmonad
	[ -f /etc/kmonad/config.kbd ] || sudo ln -s $(PWD)/config.kbd /etc/kmonad/config.kbd

font:
	mkdir -p ~/.config/fontconfig
	[ -f ~/.config/fontconfig/fonts.conf ] || ln -s $(PWD)/archlinux/fontconfig/fonts.conf ~/.config/fontconfig

xr:
	[ -f ~/.Xresources ] || ln -s $(PWD)/archlinux/gui/.Xresources ~/.Xresources

rofi:
	[ -f ~/.config/rofi/config.rasi ] || ln -s $(PWD)/archlinux/rofi.rasi ~/.config/rofi/config.rasi

zsh:
	[ -d ~/.zprezto ] || git clone --recursive https://github.com/sorin-ionescu/prezto.git "$(HOME)/.zprezto"
	for rcfile in zlogin zlogout zpreztorc zprofile zshev zshenv zshrc; do \
		rm -f ~/.$$rcfile; \
		ln -s ~/.dotfiles/zsh/$$rcfile ~/.$$rcfile ; \
	done
	[ -f ~/.p10k.zsh ] || ln -s ~/.dotfiles/p10k.zsh ~/.p10k.zsh

git:
	git config --global user.name "Qianmian Yu"
	git config --global user.email "im.qianmian.yu@gmail.com"

.PHONY: all install skills agents alacritty nvim tmux zellij fzf karabiner asdf pythonic kitty ghostty qtile kmonad font zsh

.PHONY: nosleep nosleep-test nosleep-uninstall
nosleep: nosleep-test
	/bin/sh nosleep/install.sh

nosleep-test:
	/usr/bin/plutil -lint nosleep/com.yuqianmian.nosleep.plist
	/bin/sh -n nosleep/install.sh
	/bin/sh -n nosleep/nosleep
	/usr/bin/ruby --disable-gems nosleep/test.rb

nosleep-uninstall:
	/bin/sh nosleep/install.sh uninstall
