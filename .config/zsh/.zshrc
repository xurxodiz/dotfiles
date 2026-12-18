# this needs to come first for omz plugins and so on
source $ZDOTDIR/exports.zsh

# now load OMZ specific config
source $ZDOTDIR/plugins.zsh

# commands and aliases
source $ZDOTDIR/alias.zsh

# rest
source $ZDOTDIR/other.zsh

[[ -r $ZDOTDIR/zshrc.local ]] && source $ZDOTDIR/zshrc.local
