#!/bin/sh
set -eu

# Directory of this script, so it works from any working directory
DIR=$(cd "$(dirname "$0")" && pwd)

# Check the needed programs are installed
missing=""
for prog in zsh tmux vim wget git; do
	command -v "$prog" >/dev/null 2>&1 || missing="$missing $prog"
done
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

# Install alacritty themes
if [ ! -d ~/.config/alacritty/themes ]; then
	mkdir -p ~/.config/alacritty
	git clone --depth=1 https://github.com/alacritty/alacritty-theme ~/.config/alacritty/themes
fi

# Copy config files to home folder, keeping a backup of different existing ones
for f in .tmux.conf .vimrc .zshrc; do
	if [ -e ~/"$f" ] && ! cmp -s "$DIR/$f" ~/"$f"; then
		cp -n ~/"$f" ~/"$f.bak"
	fi
	cp "$DIR/$f" ~/
done

# Alacritty config (same backup rule as above)
mkdir -p ~/.config/alacritty
if [ -e ~/.config/alacritty/alacritty.toml ] && ! cmp -s "$DIR/alacritty/alacritty.toml" ~/.config/alacritty/alacritty.toml; then
	cp -n ~/.config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml.bak
fi
cp "$DIR/alacritty/alacritty.toml" ~/.config/alacritty/

# Fontconfig: prefer the color emoji font as fallback (same backup rule as above)
mkdir -p ~/.config/fontconfig
if [ -e ~/.config/fontconfig/fonts.conf ] && ! cmp -s "$DIR/fontconfig/fonts.conf" ~/.config/fontconfig/fonts.conf; then
	cp -n ~/.config/fontconfig/fonts.conf ~/.config/fontconfig/fonts.conf.bak
fi
cp "$DIR/fontconfig/fonts.conf" ~/.config/fontconfig/
fc-cache -f >/dev/null 2>&1 || true

# Private directories for the vim undo, swap and backup files
mkdir -p ~/.vim/undo ~/.vim/swap ~/.vim/backup
chmod 700 ~/.vim/undo ~/.vim/swap ~/.vim/backup

# Install vim plugins
vim +PluginInstall +qall

# Install tmux plugins (needs a running tmux, otherwise use prefix + I)
~/.tmux/plugins/tpm/bin/install_plugins || echo "Start tmux and press prefix + I to install the tmux plugins"

echo "Done. Start a new shell with: exec zsh"
