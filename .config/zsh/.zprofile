# Login shell setup: run once per terminal tab

# Terminal app ignores any SHELL_SESSION_DIR we set
# and writes to $ZDOTDIR/.zsh_sessions; the only option is to turn the feature off.
# and it must be here before /etc/zshrc runs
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