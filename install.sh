#!/bin/sh
set -eu

# Directory of this script, so it works from any working directory
DIR=$(cd "$(dirname "$0")" && pwd)

# Check the needed programs are installed
missing=""
for prog in zsh tmux vim wget git; do
	command -v "$prog" >/dev/null 2>&1 || missing="$missing $prog"
done
# Clipboard tool: wl-copy (Wayland) or xclip (X11)
if ! command -v wl-copy >/dev/null 2>&1 && ! command -v xclip >/dev/null 2>&1; then
	missing="$missing xclip-or-wl-clipboard"
fi
if [ -n "$missing" ]; then
	echo "Please install:$missing" >&2
	exit 1
fi

# Install oh-my-zsh (do not start zsh, do not change the shell, keep .zshrc)
ZSH=~/.oh-my-zsh
if [ ! -d "$ZSH" ]; then
	RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(wget -qO- https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Download spaceship theme
ZSH_CUSTOM=$ZSH/custom
mkdir -p "$ZSH_CUSTOM/themes"
if [ ! -d "$ZSH_CUSTOM/themes/spaceship-prompt" ]; then
	git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$ZSH_CUSTOM/themes/spaceship-prompt"
fi
ln -sf "$ZSH_CUSTOM/themes/spaceship-prompt/spaceship.zsh-theme" "$ZSH_CUSTOM/themes/spaceship.zsh-theme"

# Install zsh-autosuggestions plugin
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
	git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# Install zsh-syntax-highlighting plugin
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
	git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# Install TPM
if [ ! -d ~/.tmux/plugins/tpm ]; then
	git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

# Install Vundle
if [ ! -d ~/.vim/bundle/Vundle.vim ]; then
	git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
fi

# Copy config files to home folder, keeping a backup of different existing ones
for f in .tmux.conf .vimrc .zshrc; do
	if [ -e ~/"$f" ] && ! cmp -s "$DIR/$f" ~/"$f"; then
		cp -n ~/"$f" ~/"$f.bak"
	fi
	cp "$DIR/$f" ~/
done

# Private directories for the vim undo, swap and backup files
mkdir -p ~/.vim/undo ~/.vim/swap ~/.vim/backup
chmod 700 ~/.vim/undo ~/.vim/swap ~/.vim/backup

# Install vim plugins
vim +PluginInstall +qall

# Install tmux plugins (needs a running tmux, otherwise use prefix + I)
~/.tmux/plugins/tpm/bin/install_plugins || echo "Start tmux and press prefix + I to install the tmux plugins"

echo "Done. Start a new shell with: exec zsh"
