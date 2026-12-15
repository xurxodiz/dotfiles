# Based upon:
# - 'pygmalion' oh-my-zsh theme
# - https://stackoverflow.com/questions/16147173/command-prompt-directory-styling
# - other tidbits here and there

_directory_name() {
    local realpwd=${PWD:A} git_root base="" mid="" current=""

    if [[ $realpwd == / ]]; then
        base="🌲"
    elif [[ $realpwd == ${HOME:A} ]]; then
        base="🏠"
    elif git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
        # in a git repo: its name, then the path inside it
        base=${git_root:t}
        if [[ ! $realpwd -ef $git_root ]]; then
            local rel=${realpwd#$git_root}
            mid="${rel%/*}/"
            current="%1~"
        fi
    else
        # elsewhere: the full path, with ~ for home
        local full=${(%):-%~}
        mid="${full%/*}/"
        current=${${(%):-%1~}#/}
    fi
    # base folder in magenta, intermediate path in cyan, current folder in yellow
    echo "%F{magenta}$base%F{cyan}$mid%F{yellow}$current%f"
}

# one call to get all git info needed!
# will show git branch (green), dirty marker and unpushed arrows, in brackets
_git_info() {
    local st line oid="" branch="" ahead="" dirty=""
    st=$(git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null) || return

    for line in ${(f)st}; do
        case $line in
            ('# branch.oid '*)  oid=${line#\# branch.oid } ;;
            ('# branch.head '*) branch=${line#\# branch.head } ;;
            ('# branch.ab '*)   ahead=${${line#\# branch.ab +}%% *} ;;
            ('#'*)              ;;
            (*)                 dirty=1 ;;  # changed, staged, untracked or conflicted file
        esac
    done

    local info push=""
    if [[ $branch == '(detached)' ]]; then
        info=${oid[1,7]}
    else
        info=${branch//\%/%%}
        # no branch.ab line: no upstream, or the upstream is gone
        if [[ -z $ahead ]]; then
            push="🔼"
        elif (( ahead > 0 )); then
            push="⬆️ "
        fi
    fi
    [[ -n $dirty ]] && info+="%F{yellow}⚡"

    echo " (%F{green}$info%f$push)"
}

# template for active env
_vsn_segment() {
    echo " (%F{blue}$1 ${2//\%/%%}%f)"
}

# does the directory contain such files?
_is_in_project() {
    local dir=$PWD f
    while true; do
        for f in "$@"; do
            [[ -e $dir/$f ]] && return 0
        done
        [[ $dir == / ]] && return 1
        dir=${dir:h}
    done
}

# is tool X in mise PATH?
_mise_version() {
    local bin=${path[(r)*/mise/installs/$1/*]}
    [[ -n $bin ]] && echo ${${bin#*/installs/$1/}%%/*}
}

_vsn_elixir() {
    _is_in_project mix.exs || return
    local version=$(_mise_version elixir)
    # strip otp version, eg: 1.20.4-otp-29 -> 1.20.4
    [[ -n $version ]] && _vsn_segment ex ${version%-otp-*}
}

_vsn_erlang() {
    _is_in_project mix.exs rebar.config || return
    local version=$(_mise_version erlang)
    [[ -n $version ]] && _vsn_segment erl $version
}

_vsn_python() {
    (( $+commands[uv] )) || return
    [[ -n $VIRTUAL_ENV ]] \
        || _is_in_project pyproject.toml setup.py requirements.txt uv.lock .python-version \
        || return
    # uv looks at, in order: active venv, the project's .venv, or its pinned version
    local version=$(uv python find --show-version 2>/dev/null)
    [[ -n $version ]] && _vsn_segment py $version
}

prompt_starfox() {
    local time="[%F{yellow}%D{%H:%M:%S}%f] "
    local dir="[$(_directory_name)]"
    local langs="$(_vsn_python)$(_vsn_elixir)$(_vsn_erlang)"
    local gitinfo=$(_git_info)

    local nl=$'\n%{\r%}'
    local post_prompt='%(?.%F{cyan}.%F{red}(%?%) )❯%f '

    PROMPT="$time$dir$langs$gitinfo$nl$post_prompt"
}

precmd_functions+=(prompt_starfox)
