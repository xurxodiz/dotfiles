# Based upon:
# - 'pygmalion' oh-my-zsh theme
# - https://stackoverflow.com/questions/16147173/command-prompt-directory-styling
# - get_unpushed_commits from egarcia (adapted)

_directory_name() {

    local BASE_PROMPT=""
    local PATH_PROMPT=""
    local CURRENT_PROMPT=""

    local REALPWD=$(realpath $PWD)

    if [[ $REALPWD = / ]]; then
        BASE_PROMPT="🌲"
        PATH_PROMPT=""
        CURRENT_PROMPT=""

    elif [[ $REALPWD = $HOME ]]; then
        BASE_PROMPT="🏠"
        PATH_PROMPT=""
        CURRENT_PROMPT=""

    else
        if [[ -d $(git rev-parse --show-toplevel 2>/dev/null) ]]; then
            # We're in a git repo.
            local GIT_ROOT=$(git rev-parse --show-toplevel)
            BASE_PROMPT=$(basename ${GIT_ROOT})
            if [[ $REALPWD -ef $GIT_ROOT ]]; then
                # We're in the root: display only this folder
                PATH_PROMPT=""
                CURRENT_PROMPT=""
            else
                # We're not in the root: display root and also path from it
                local PATH_TO_CURRENT="${REALPWD#$GIT_ROOT}"

                PATH_PROMPT="${PATH_TO_CURRENT%/*}/"
                CURRENT_PROMPT="%1~"
            fi
        else
            # We're not in a git repo: display full path
            local PATH_TO_CURRENT="$(print -P %~)"
            local CURRENT="$(print -P %1~)"

            BASE_PROMPT=""
            PATH_PROMPT="${PATH_TO_CURRENT%/*}/"
            CURRENT_PROMPT="${CURRENT#/}"
        fi
    fi
    # base folder in magenta, intermediate path in cyan, current folder in yellow
    echo "%{$fg[magenta]%}${BASE_PROMPT}%{$reset_color%}%{$fg[cyan]%}${PATH_PROMPT}%{$reset_color%}%{$fg[yellow]%}${CURRENT_PROMPT}%{$reset_color%}"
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
    _starfox_langs+=" (%{$fg[blue]%}$1 ${2//\%/%%}%{$reset_color%})"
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

_exit_color() {
    local LAST_EXIT_CODE=$?
    if [[ $LAST_EXIT_CODE -ne 0 ]]; then
        color="red"
    else
        color="cyan"
    fi;
    echo $color
}

_error_code() {
  echo "%(?..(%?%) )"
}

prompt_starfox() {
    ZSH_THEME_GIT_PROMPT_PREFIX=""
    ZSH_THEME_GIT_PROMPT_SUFFIX=""
    ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[yellow]%}⚡%{$reset_color%}"
    ZSH_THEME_GIT_PROMPT_CLEAN=""
    MY_GIT_PREFIX=" %{$reset_color%}(%{$fg[green]%}"
    MY_GIT_SUFIX="%{$reset_color%})"

    local base_prompt="[$(_directory_name)]"
    local langs="$(_vsn_python)$(_vsn_elixir)$(_vsn_erlang)"

    # git_prompt_info provided by zsh
    gitpromptinfo=$(git_prompt_info)
    if [ -n "$gitpromptinfo" ]; then
        local gitinfo="$MY_GIT_PREFIX$gitpromptinfo$(_get_unpushed_commits)$MY_GIT_SUFIX"
    else
        local gitinfo=""
    fi;

    local post_prompt='%{$fg[$(exit_color)]%}$(error_code)❯%{$reset_color%} '

    local time="[%{$fg[yellow]%}$(date +%H:%M:%S)%{$reset_color%}] "
    local nl=$'\n%{\r%}'

    PROMPT="$time$base_prompt$langs$gitinfo$nl$post_prompt"
}

precmd_functions+=(prompt_starfox)


