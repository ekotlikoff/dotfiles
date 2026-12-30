# Setup fzf
# ---------
#
# Taken from fzf/shell/key-bindings.zsh and modified slightly (removed unwanted bindings and altered keys)
local _fzf_prefix=""
if [[ -d "/opt/homebrew/opt/fzf" ]]; then
  _fzf_prefix="/opt/homebrew/opt/fzf"
elif [[ -d "/usr/local/opt/fzf" ]]; then
  _fzf_prefix="/usr/local/opt/fzf"
fi

if [[ -n "$_fzf_prefix" && ":$PATH:" != *":${_fzf_prefix}/bin:"* ]]; then
  export PATH="${PATH:+${PATH}:}${_fzf_prefix}/bin"
fi

if ! command -v fzf >/dev/null 2>&1; then
  unset _fzf_prefix
  return
fi

if command -v rg >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# Auto-completion
# ---------------
[[ $- == *i* && -n "$_fzf_prefix" ]] && source "${_fzf_prefix}/shell/completion.zsh" 2> /dev/null
unset _fzf_prefix

# Key bindings
# ------------
# source "/usr/local/opt/fzf/shell/key-bindings.zsh"
#     ____      ____
#    / __/___  / __/
#   / /_/_  / / /_
#  / __/ / /_/ __/
# /_/   /___/_/ key-bindings.zsh
#
# - $FZF_TMUX_OPTS
# - $FZF_CTRL_T_COMMAND
# - $FZF_CTRL_T_OPTS
# - $FZF_CTRL_R_OPTS
# - $FZF_ALT_C_COMMAND
# - $FZF_ALT_C_OPTS

# Key bindings
# ------------

# The code at the top and the bottom of this file is the same as in completion.zsh.
# Refer to that file for explanation.
if 'zmodload' 'zsh/parameter' 2>'/dev/null' && (( ${+options} )); then
  __fzf_key_bindings_options="options=(${(j: :)${(kv)options[@]}})"
else
  () {
    __fzf_key_bindings_options="setopt"
    'local' '__fzf_opt'
    for __fzf_opt in "${(@)${(@f)$(set -o)}%% *}"; do
      if [[ -o "$__fzf_opt" ]]; then
        __fzf_key_bindings_options+=" -o $__fzf_opt"
      else
        __fzf_key_bindings_options+=" +o $__fzf_opt"
      fi
    done
  }
fi

'emulate' 'zsh' '-o' 'no_aliases'

{

[[ -o interactive ]] || return 0

# CTRL-F - Paste the selected file path(s) into the command line
__fsel() {
  if [[ -n "${FZF_BLOCKED_DIRS_REGEX:-}" && "$PWD" =~ $FZF_BLOCKED_DIRS_REGEX ]]; then
    print -u2 "fzf: disabled at large root ($PWD); cd into a subdirectory first"
    return 1
  fi
  local cmd="${FZF_CTRL_T_COMMAND:-"command find -L . -mindepth 1 \\( -path '*/\\.*' -o -fstype 'sysfs' -o -fstype 'devfs' -o -fstype 'devtmpfs' -o -fstype 'proc' \\) -prune \
    -o -type f -print \
    -o -type d -print \
    -o -type l -print 2> /dev/null | cut -b3-"}"
  setopt localoptions pipefail no_aliases 2> /dev/null
  local item
  eval "$cmd" | FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} --reverse --bind=ctrl-z:ignore $FZF_DEFAULT_OPTS $FZF_CTRL_T_OPTS" $(__fzfcmd) -m "$@" | while read item; do
    echo -n "${(q)item} "
  done
  local ret=$?
  echo
  return $ret
}

__fzfcmd() {
  [ -n "$TMUX_PANE" ] && { [ "${FZF_TMUX:-0}" != 0 ] || [ -n "$FZF_TMUX_OPTS" ]; } &&
    echo "fzf-tmux ${FZF_TMUX_OPTS:--d${FZF_TMUX_HEIGHT:-40%}} -- " || echo "fzf"
}

fzf-file-widget() {
  LBUFFER="${LBUFFER}$(__fsel)"
  local ret=$?
  zle reset-prompt
  return $ret
}
zle     -N            fzf-file-widget
bindkey -M emacs '^F' fzf-file-widget
bindkey -M vicmd '^F' fzf-file-widget
bindkey -M viins '^F' fzf-file-widget

# / - Paste the selected command from history into the command line
fzf-history-widget() {
  local selected num
  setopt localoptions noglobsubst noposixbuiltins pipefail no_aliases 2> /dev/null
  selected=( $(fc -rl 1 | perl -ne 'print if !$seen{(/^\s*[0-9]+\**\s+(.*)/, $1)}++' |
    FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} $FZF_DEFAULT_OPTS -n2..,.. --tiebreak=index --bind=ctrl-r:toggle-sort,ctrl-z:ignore $FZF_CTRL_R_OPTS --query=${(qqq)LBUFFER} +m" $(__fzfcmd)) )
  local ret=$?
  if [ -n "$selected" ]; then
    num=$selected[1]
    if [ -n "$num" ]; then
      zle vi-fetch-history -n $num
    fi
  fi
  zle reset-prompt
  return $ret
}
zle     -N            fzf-history-widget
bindkey -M vicmd '/'  fzf-history-widget
bindkey -M viins '^R' fzf-history-widget
bindkey -M emacs '^R' fzf-history-widget

# CTRL-G - Search for file based on contents with ripgrep, open selected file in vim
bindkey -M emacs -s '^G' "$DOT/bin/rgfzf^M"
bindkey -M vicmd -s '^G' "$DOT/bin/rgfzf^M"
bindkey -M viins -s '^G' "$DOT/bin/rgfzf^M"

} always {
  eval $__fzf_key_bindings_options
  'unset' '__fzf_key_bindings_options'
}
