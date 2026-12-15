# Based upon:
# - 'pygmalion' oh-my-zsh theme
# - https://stackoverflow.com/questions/16147173/command-prompt-directory-styling
# - get_unpushed_commits from egarcia (adapted)
# - other tidbits here and there

# read by oh-my-zsh's git_prompt_info
ZSH_THEME_GIT_PROMPT_PREFIX=""
ZSH_THEME_GIT_PROMPT_SUFFIX=""
ZSH_THEME_GIT_PROMPT_DIRTY="%F{yellow}⚡%f"
ZSH_THEME_GIT_PROMPT_CLEAN=""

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

_get_unpushed_commits () {
    no_remote_branch="no-remote-branch"

    is_git_repo=$(git rev-parse --is-inside-work-tree 2> /dev/null || echo false)
    unpushed_commits="git cherry -vv 2> /dev/null"
    if "$is_git_repo"; then
        output_unpushed=`eval $unpushed_commits || echo $no_remote_branch`
        if [ "$output_unpushed" = "$no_remote_branch" ]; then
            output="🔼";
        else
            quantity=`eval $unpushed_commits | wc -l | tr -d '[:space:]'`
            case $quantity in
                "0")  output="";;
                *)    output="⬆️ ";;
            esac
        fi;
    else
        output=""
    fi;
    echo $output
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

    # git branch (green), dirty marker and unpushed arrows, in brackets
    local gitinfo=$(git_prompt_info)
    [[ -n $gitinfo ]] && gitinfo=" (%F{green}$gitinfo$(_get_unpushed_commits)%f)"

    local nl=$'\n%{\r%}'
    local post_prompt='%(?.%F{cyan}.%F{red}(%?%) )❯%f '

    PROMPT="$time$dir$langs$gitinfo$nl$post_prompt"
}

precmd_functions+=(prompt_starfox)
