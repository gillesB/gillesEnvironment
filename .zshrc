# Only start tmux if it is not yet running, we are not already inside tmux
# and we are on localhost. Kept at the top so oh-my-zsh is not loaded twice.
if [[ -o interactive && -z "$TMUX" && -z "$SSH_CONNECTION" ]] \
    && command -v tmux >/dev/null && ! tmux info &>/dev/null; then
  tmux
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Theme, installed by install.sh into $ZSH/custom/themes
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="spaceship"

# Spaceship settings must be set before oh-my-zsh is sourced
SPACESHIP_TIME_SHOW=true
SPACESHIP_EXIT_CODE_SHOW=true

SPACESHIP_PROMPT_ORDER=(
  time          # Time stamps section
  user          # Username section
  host          # Hostname section
  dir           # Current directory section
  git           # Git section (git_branch + git_status)
  package       # Package version
  node          # Node.js section
  ruby          # Ruby section
  golang        # Go section
  php           # PHP section
  rust          # Rust section
  docker        # Docker section
  kubectl       # Kubectl context (only shown if SPACESHIP_KUBECTL_SHOW=true)
  aws           # Aws section
  python        # Python section (virtualenv + pyenv)
  exec_time     # Execution time
  exit_code     # Exit code section
  line_sep      # Line break
  jobs          # Background jobs indicator
  char          # Prompt character
)

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Add wisely, as too many plugins slow down shell startup.
# zsh-syntax-highlighting must stay the last plugin
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

# Optional machine specific settings (PATH, SPACESHIP_* ...) in ~/.zshrc.local
# Sourced before oh-my-zsh. Define a zshrc_local_post function there for
# anything that needs oh-my-zsh to be loaded.
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

source "$ZSH/oh-my-zsh.sh"

# User configuration
export EDITOR='vim'
export VISUAL='vim'

# cd into a directory by typing its name
setopt AUTO_CD
# case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Up/Down search the history for the text typed so far
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

alias ll='ls -lah'
alias ..='cd ..'
alias grep='grep --color=auto'

# open files with the default application without blocking the shell
open() { nohup xdg-open "$@" >/dev/null 2>&1 & disown; }

# Machine specific settings that need oh-my-zsh to be loaded (completion, ...)
(( $+functions[zshrc_local_post] )) && zshrc_local_post
