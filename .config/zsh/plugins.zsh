# oh-my-zsh / zsh plugins managed by zgenom

export ZSH_CUSTOM=$ZDOTDIR/custom
export ZSH_CACHE_DIR=$XDG_CACHE_HOME/zsh
export ZSH_COMPDUMP=$ZSH_CACHE_DIR/.zcompdump-${(%):-%m}-$ZSH_VERSION

# permission conflict with homebrew, disable check
export ZSH_DISABLE_COMPFIX=true
# omz already runs it
ZGEN_AUTOLOAD_COMPINIT=0
# rebuild init.zsh when this file changes
ZGEN_RESET_ON_CHANGE=($ZDOTDIR/plugins.zsh)

ZSH_THEME=starfox

# activate a project's .venv on cd (oh-my-zsh python plugin),
# so editors started there use its tools, e.g. the project's ruff
# (not exported as only the zsh plugin will read it)
PYTHON_AUTO_VRUN=true
PYTHON_AUTO_VRUN_RECURSIVE=true

# Install zgenom on first run
zgenom_dir=${XDG_DATA_HOME:-$HOME/.local/share}/zgenom
[[ -d $zgenom_dir ]] || git clone --quiet https://github.com/jandamm/zgenom.git $zgenom_dir
source $zgenom_dir/zgenom.zsh
unset zgenom_dir

# update everything every 7 days (default)
zgenom autoupdate

if ! zgenom saved; then
  # oh-my-zsh base
  zgenom ohmyzsh

  # oh-my-zsh plugins
  zgenom ohmyzsh plugins/colored-man-pages
  zgenom ohmyzsh plugins/direnv
  zgenom ohmyzsh plugins/docker
  zgenom ohmyzsh plugins/docker-compose
  zgenom ohmyzsh plugins/fzf
  zgenom ohmyzsh plugins/git
  zgenom ohmyzsh plugins/gitfast
  zgenom ohmyzsh plugins/mise
  zgenom ohmyzsh plugins/python
  zgenom ohmyzsh plugins/uv
  zgenom ohmyzsh plugins/z

  # third-party plugins

  zgenom load --completion zsh-users/zsh-completions src
  # fzf before the others below
  zgenom load Aloxaf/fzf-tab
  zgenom load zsh-users/zsh-autosuggestions
  # syntax highlight must be last
  zgenom load zsh-users/zsh-syntax-highlighting

  # other weekly updates
  {
    # depends on where mise comes from
    if [[ -n $HOMEBREW_PREFIX && ${commands[mise]:A} == $HOMEBREW_PREFIX/* ]]; then
      brew upgrade --quiet mise
    else
      mise self-update -y
    fi
    mise upgrade
    mise prune -y
    nvim --headless "+Lazy! sync" "+MasonToolsUpdateSync" +qa
  } &>$XDG_STATE_HOME/zsh/updates.log &!

  zgenom save
fi