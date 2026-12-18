# manage dotfiles
dotgit() {
  # the work tree is $HOME: anything that deletes untracked files would wipe it
  case $1 in
    (clean|wipe|fresh)
      print -u2 "dotgit: refusing '$1', the work tree is \$HOME"
      return 1 ;;
  esac
  git --git-dir="$XDG_DATA_HOME/dotfiles" --work-tree="$HOME" "$@"
}
# complete like git, inside the dotfiles repo
_dotgit() { local -x GIT_DIR="$XDG_DATA_HOME/dotfiles" GIT_WORK_TREE="$HOME"; local service=git; _git "$@" }
compdef _dotgit dotgit
# dotgit add: offer only changed tracked files, never scan all of $HOME
zstyle -e ':completion:*:*:git-add:argument-rest:*' tag-order \
  '[[ $GIT_WORK_TREE == $HOME ]] && reply=(modified-files -)'

alias more='less'

# gron
alias ungron="gron --ungron"

sandbox () {
  cd "$(mktemp -d)" || return
  [[ -n $1 ]] && mkdir -p "$1" && cd "$1"
}

boop () {
  local last="$?"
  if [[ "$last" == '0' ]]; then
    say great
  else
    say damnit
  fi
  return $last
}

# kill by pid, :port or name, asking first; force it if it won't stop
murder() {
  local -U pids
  case $1 in
    (<->)   pids=($1) ;;                                   # murder 123
    (:<->)  pids=(${(f)"$(lsof -ti $1)"}) ;;               # murder :3000
    ('')    print -u2 "usage: murder <pid | :port | name>"; return 1 ;;
    (*)     pids=(${(f)"$(pgrep -if -- $1)"}) ;;           # murder ruby
  esac
  (( $#pids )) || { print -u2 "murder: nothing matches '$1'"; return 1 }
  local pid i
  for pid in $pids; do
    [[ $pid == $$ ]] && continue
    read -q "?murder $(ps -o command= -p $pid) (pid $pid)? " || { print; continue }
    print
    # if it fails (eg not our process), kill -9 won't work either
    kill $pid || continue
    # give it 3 seconds to stop, then force it
    for i in {1..30}; do kill -0 $pid 2>/dev/null || continue 2; sleep 0.1; done
    kill -9 $pid
  done
}

# integrate fzf with z
unalias z 2>/dev/null
z() {
  (( $# )) && zshz "$@" 2>/dev/null && return
  local dir
  dir=$(zshz -l 2>&1 | fzf --height 40% --nth 2.. --inline-info +s --tac --query "${*##-* }" | sed 's/^[0-9,.]* *//')
  [[ -n $dir ]] && cd "$dir"
}

alias ll="ls -lisah"

# get on with the times
alias vim=nvim vi=nvim

alias running='pgrep -ifl'
