# this needs to come first for omz plugins and so on
source $XDG_CONFIG_HOME/zsh/.exports.zsh

# now load OMZ specific config
source $XDG_CONFIG_HOME/zsh/.plugins.zsh

# rest of values
source $XDG_CONFIG_HOME/zsh/.main.zshrc
source $XDG_CONFIG_HOME/zsh/.alias.zsh

if [ -e $XDG_CONFIG_HOME/zsh/.local.zshrc ]
then
    source $XDG_CONFIG_HOME/zsh/.local.zshrc
fi
