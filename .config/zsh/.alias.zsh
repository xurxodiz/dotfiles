# manage dotfiles
dotgit() { git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" "$@" }
# complete like git, inside the dotfiles repo
_dotgit() { local -x GIT_DIR="$HOME/.dotfiles" GIT_WORK_TREE="$HOME"; local service=git; _git "$@" }
compdef _dotgit dotgit
# dotgit add: offer only changed tracked files, never scan all of $HOME
zstyle -e ':completion:*:*:git-add:argument-rest:*' tag-order \
  '[[ $GIT_WORK_TREE == $HOME ]] && reply=(modified-files -)'

alias more='less'

# go to git repo root
alias groot='cd $(git root)'

# gron
alias ungron="gron --ungron"

# useful
alias ..='cd ..'
alias ...="cd ../.."

sandbox () {
  cd "$(mktemp -d)"
  chmod -R 0700 .
  if [[ $# -eq 1 ]]; then
    \mkdir -p "$1"
    cd "$1"
    chmod -R 0700 .
  fi
}

boop () {
  local last="$?"
  if [[ "$last" == '0' ]]; then
    say great
  else
    say damnit
  fi
  $(exit "$last")
}

function mkcd { mkdir -p "$1"; cd "$1"; }

alias _="cd $(mktemp -d) ; "

# integrate fzf with z
unalias z 2>/dev/null
z() {
  (( $# )) && zshz "$@" 2>/dev/null && return
  local dir
  dir=$(zshz -l 2>&1 | fzf --height 40% --nth 2.. --reverse --inline-info +s --tac --query "${*##-* }" | sed 's/^[0-9,.]* *//')
  [[ -n $dir ]] && cd "$dir"
}

alias ll="ls -lisah"

# get on with the times
alias vim=nvim vi=nvim