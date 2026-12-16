# ensure uniqueness (no duplicates)
typeset -U path PATH

# some utility scripts are useful to have in ~/bin
# some scripts (stack) install things in ~/.local/bin
path=($HOME/bin $HOME/.local/bin $path)

# -R makes it support ANSI colors
# -F makes it exit automatically if one screen only
export PAGER='less -RF'

# theme works in its own way
export VIRTUAL_ENV_DISABLE_PROMPT=1

# FZF
mkdir -p $XDG_STATE_HOME/fzf
export FZF_DEFAULT_OPTS="-m -1 -0 --history=$XDG_STATE_HOME/fzf/history --reverse --min-height 15 --bind '?:toggle-preview' --color=dark"
export FZF_COMPLETION_OPTS="--preview=\"file -b {}\" --preview-window=down:1"
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:wrap:hidden"
export FZF_ALT_C_OPTS="--preview 'ls -A {}' --preview-window right:25%:hidden"
export FZF_DEFAULT_COMMAND='rg --hidden --follow -uuu --files --no-messages'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# HISTFILE is used by interactive shells only.
# Plus, sub shells & external commands don't need this var.
# Hence, we put it in .zshrc and don't export it.
HISTFILE=$XDG_STATE_HOME/zsh/history
# it's not created automatically and history won't be saved otherwise
mkdir -p ${HISTFILE:h}

# jumping around with z
export ZSHZ_DATA="$XDG_STATE_HOME/.z"

# history of less
export LESSHISTFILE="$XDG_STATE_HOME"/less/history
mkdir -p ${LESSHISTFILE:h} 

# moves python history into XDG_STATE_HOME
mkdir -p $XDG_STATE_HOME/python
export PYTHONSTARTUP=$XDG_STATE_HOME/python/history

# force wget to use XDG
mkdir -p $XDG_DATA_HOME/wget
export hsts_file="$XDG_DATA_HOME/wget/hsts"

# docker xdg
export DOCKER_CONFIG="$XDG_CONFIG_HOME"/docker

# node repl history xdg
export NODE_REPL_HISTORY="$XDG_DATA_HOME"/node_repl_history

# npm xdg
export NPM_CONFIG_USERCONFIG=$XDG_CONFIG_HOME/npm/npmrc

# postgresql history xdg
export PSQL_HISTORY="$XDG_DATA_HOME/psql_history"

# hex xdg
export MIX_XDG=1
