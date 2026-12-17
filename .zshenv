# Parameters set here are sourced for _every_ shell
# (unless invoked with zsh -f)

# XDG base dirs
: ${XDG_CONFIG_HOME:=$HOME/.config}
: ${XDG_CACHE_HOME:=$HOME/.cache}
: ${XDG_DATA_HOME:=$HOME/.local/share}
: ${XDG_STATE_HOME:=$HOME/.local/state}
export XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME

# Needs to be set here, so Zsh can find your other dotfiles. 
ZDOTDIR=$XDG_CONFIG_HOME/zsh
