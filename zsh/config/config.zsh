export CLICOLOR=true

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

unsetopt beep
unsetopt flow_control
[[ -t 0 ]] && stty -ixon 2>/dev/null
setopt LOCAL_OPTIONS # allow functions to have local options
setopt LOCAL_TRAPS # allow functions to have local traps
setopt COMPLETE_IN_WORD
setopt INTERACTIVE_COMMENTS
setopt PROMPT_SUBST

setopt SHARE_HISTORY # share history between zsh sessions
setopt APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS  # don't record dupes in history
setopt HIST_IGNORE_SPACE     # prefix command with a space to keep it out of history

setopt AUTO_PUSHD            # push visited directories onto stack for cd -<Tab>
setopt PUSHD_IGNORE_DUPS
