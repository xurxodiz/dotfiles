# ensure uniqueness (no duplicates)
typeset -U path PATH

# personal scripts, and mise if installed by mise.run
path=($HOME/.local/bin $path)

# get on with the times
export EDITOR=nvim
export VISUAL=nvim

# -R makes it support ANSI colors
# -F makes it exit automatically if one screen only
export PAGER='less -RF'

# theme works in its own way
export VIRTUAL_ENV_DISABLE_PROMPT=1

# FZF
export FZF_DEFAULT_OPTS="-m -1 -0 --history=$XDG_STATE_HOME/fzf/history --reverse --min-height 15 --bind '?:toggle-preview' --color=dark"
export FZF_COMPLETION_OPTS="--preview=\"file -b {}\" --preview-window=down:1"
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:wrap:hidden"
export FZF_ALT_C_OPTS="--preview 'ls -A {}' --preview-window right:25%:hidden"
export FZF_DEFAULT_COMMAND="rg --files --follow"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers {}'"

# ------
# The XDG block
# ------

# folders these tools need but won't create themselves:
# fzf, erl, less, node and python history, wget hsts, zsh history and z
() {
    local d
    for d; do [[ -d $d ]] || mkdir -p $d; done
} $XDG_STATE_HOME/{fzf,erlang,less,python,zsh} $XDG_DATA_HOME/wget

# claude
export CLAUDE_CONFIG_DIR=$XDG_CONFIG_HOME/claude

# copilot
export COPILOT_HOME=$XDG_CONFIG_HOME/copilot

# docker
export DOCKER_CONFIG="$XDG_CONFIG_HOME"/docker

# erl / iex: keep shell history across sessions, in XDG state
export ERL_AFLAGS="-kernel shell_history enabled -kernel shell_history_path '\"$XDG_STATE_HOME/erlang/history\"'"

# homebrew
# plain `brew bundle` (install, check, cleanup, dump) uses the tracked Brewfile
export HOMEBREW_BUNDLE_FILE=$XDG_CONFIG_HOME/homebrew/Brewfile

# hex
export MIX_XDG=1

# less
export LESSHISTFILE=$XDG_STATE_HOME/less/history

# kubernetes
export KUBECONFIG=$XDG_CONFIG_HOME/kube/config
export KUBECACHEDIR=$XDG_CACHE_HOME/kube

# python 3.13+ reads PYTHON_HISTORY
export PYTHON_HISTORY=$XDG_STATE_HOME/python/history
# pythonrc handles older ones (macOS)
export PYTHONSTARTUP=$XDG_CONFIG_HOME/python/pythonrc

# rg
export RIPGREP_CONFIG_PATH=$XDG_CONFIG_HOME/ripgrep/config

# wget only reads its config from here if told to
export WGETRC=$XDG_CONFIG_HOME/wget/wgetrc

# wine
export WINEPREFIX=$XDG_DATA_HOME/wine

# jumping around with z
# (its lockfile goes next to it, so keep it in a folder)
export ZSHZ_DATA="$XDG_STATE_HOME/zsh/z"