# useful regex mass renaming
autoload -U zmv

# sensible history options
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS
unsetopt SHARE_HISTORY

# called before a history line is saved.  See zshmisc(1).
function zshaddhistory() {
  # Prevent the command from being written to history before it's
  # executed; save it to LASTHIST instead.  Write it to history
  # in precmd.
  LASTHIST=$1
  # Return value 2: "... the history line will be saved on the internal
  # history list, but not written to the history file".
  return 2
}

#
# store commands in history file only if they return success
#

# zsh hook called before the prompt is printed.  See zshmisc(1).
function precmd() {
  # Write the last command if successful, using the history buffered by
  # zshaddhistory().
  if [[ $? == 0 && -n $LASTHIST && -n $HISTFILE ]] ; then
    print -sr -- "${LASTHIST%$'\n'}"
  fi
  # clear this variable after saving it
  # (arrow up still retrieves, it's a different history)
  LASTHIST=
}

# http://chneukirchen.org/blog/archive/2012/02/10-new-zsh-tricks-you-may-not-know.html
# This will make C-z on the command line resume vi again, so you can toggle between them easily. Even if you typed something already!
foreground-vi() {
    fg %?vim
}
zle -N foreground-vi
bindkey '^Z' foreground-vi

# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enable group support
zstyle ':completion:*:descriptions' format '[%d]'
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# preview directory's content with when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
# switch group using `,` and `.`
zstyle ':fzf-tab:*' switch-group ',' '.'

# xan (bash-style completion, needs bashcompinit first)
autoload -Uz bashcompinit && bashcompinit
function __xan {
    xan compgen "$1" "$2" "$3"
}
complete -F __xan -o default xan
