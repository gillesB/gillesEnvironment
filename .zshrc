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
  aws           # Aws section
  venv          # virtualenv section
  pyenv         # Pyenv section
  exec_time     # Execution time
  exit_code     # Exit code section
  line_sep      # Line break
  jobs          # Background jobs indicator
  char          # Prompt character
)

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source "$ZSH/oh-my-zsh.sh"

# User configuration
export EDITOR='vim'

# open files with the default application without blocking the shell
open() { nohup xdg-open "$@" >/dev/null 2>&1 & disown; }
