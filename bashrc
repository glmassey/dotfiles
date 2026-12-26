# Personal commands (claude, sugoi); added once, even when this file is read again
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# The current folder, last, so that real commands win
case ":$PATH:" in
  *":.:"*) ;;
  *) export PATH="$PATH:." ;;
esac

# Everything below is for interactive shells only
[[ $- != *i* ]] && return

# History, shared between windows
HISTSIZE=10000
HISTFILESIZE=10000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
PROMPT_COMMAND='history -a; history -n'

# Colors
command -v vivid >/dev/null && export LS_COLORS="$(vivid generate catppuccin-mocha)"

# Tab completion: ignore case, show matches at once
[[ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]] && . /opt/homebrew/etc/profile.d/bash_completion.sh
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'

# Ctrl+left and ctrl+right move by word
bind '"\e[1;5C": forward-word'
bind '"\e[1;5D": backward-word'

# Aliases
if command -v eza >/dev/null; then
  alias ls='eza --icons'
  alias ll='eza -la --icons'
  alias la='eza -a --icons'
else
  alias ll='ls -la'
  alias la='ls -a'
fi
alias clauded='claude --dangerously-skip-permissions'

# Prompt
command -v starship >/dev/null && eval "$(starship init bash)"

# Editor: nvim where it is installed, vi on a bare server. With nvim, man pages open in it too
# (search with /, K on a reference follows it, q quits); without it, man keeps its usual pager.
if command -v nvim >/dev/null; then export EDITOR=nvim MANPAGER='nvim +Man!'; else export EDITOR=vi; fi

# Fuzzy search: Ctrl-R history, Ctrl-T files, Alt-C folders
command -v fzf >/dev/null && eval "$(fzf --bash)"
