# Each new shell auto-imports all environment variables.
# Hence exporting needs to be done only once.
# Also, all non-login shells are descendants of a login shell.
# Ergo, exports need to be done in the login shell only.
# Hence, we put exports in .zprofile

# Only vars needed by external commands should be exported.
# Note that you can export vars w/out assigning a value to them.
export XDG_CONFIG_HOME
export XDG_CACHE_HOME=~/.cache
export XDG_DATA_HOME=~/.local/share
export XDG_STATE_HOME=~/.local/state
export EDITOR=nvim
export VISUAL=nvim

# Terminal app ignores any SHELL_SESSION_DIR we set
# and writes to $ZDOTDIR/.zsh_sessions; the only option is to turn the feature off.
export SHELL_SESSIONS_DISABLE=1

# Add homebrew to PATH for both Silicon and Intel chips
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x $brew ]]; then
    eval "$($brew shellenv)"
    break
  fi
done
unset brew

# mise shims either from Homebrew (already on PATH here) or ~/.local/bin (mise.run)
mise_bin=${commands[mise]:-$HOME/.local/bin/mise}
[[ -x $mise_bin ]] && eval "$($mise_bin activate zsh --shims)"
unset mise_bin