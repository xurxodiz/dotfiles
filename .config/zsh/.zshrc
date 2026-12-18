# this needs to come first for omz plugins and so on
source $ZDOTDIR/.exports.zsh

# now load OMZ specific config
source $ZDOTDIR/.plugins.zsh

# rest of values
source $ZDOTDIR/.main.zshrc
source $ZDOTDIR/.alias.zsh

[[ -r $ZDOTDIR/zshrc.local ]] && source $ZDOTDIR/zshrc.local
