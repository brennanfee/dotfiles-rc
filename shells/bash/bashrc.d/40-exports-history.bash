#!/usr/bin/env bash

# Bash strict mode
# shellcheck disable=SC2154
([[ -n ${ZSH_EVAL_CONTEXT} && ${ZSH_EVAL_CONTEXT} =~ :file$ ]] \
  || [[ -n ${BASH_VERSION} ]] && (return 0 2> /dev/null)) && SOURCED=true || SOURCED=false
if ! ${SOURCED}; then
  set -o errexit  # same as set -e
  set -o nounset  # same as set -u
  set -o errtrace # same as set -E
  set -o pipefail
  set -o posix
  #set -o xtrace # same as set -x, turn on for debugging

  shopt -s extdebug
  IFS=$(printf '\n\t')
fi
# END Bash strict mode

# For other history ideas check out these articles:
#
# https://unix.stackexchange.com/questions/18212/bash-history-ignoredups-and-erasedups-setting-conflict-with-common-history
#
# https://askubuntu.com/questions/80371/bash-history-handling-with-multiple-terminals
#
# https://unix.stackexchange.com/questions/48713/how-can-i-remove-duplicates-in-my-bash-history-preserving-order
#

# Bash options
# Make bash append rather than overwrite the history on disk
shopt -s histappend

# Store multi-line commands in a single history entry
shopt -s cmdhist

# Show a history substitution line rather than directly executing it
shopt -s histverify

# History environment variables
HISTCONTROL="ignoreboth:erasedups"
HISTIGNORE="&:[ ]*:[ \t]*:[fb]g:exit:ls:ls -la:sl:ll:la:lls:lla:pwd:cd:cd -:cdp:cdpp:cdd:cdi:cdt:cdtp"
HISTIGNORE+=":cdm:cdmp:cdv:cdb:cdc:cdx:cdh:cdr:cdw:* --help:* -h:history:history *:man:man *:date"
# HISTTIMEFORMAT="%Y-%m-%d %H:%M:%S  "
HISTFILESIZE=200000
HISTSIZE=10000
HISTFILE="${XDG_STATE_HOME:-$(user_dirs STATE)}/bash/history"

# Initialize it if needed
[ -e "$HISTFILE" ] || { mkdir -p "$(dirname "$HISTFILE")" && (
  umask 077
  touch "$HISTFILE"
); }

# Append each command to the shared history file as soon as it finishes, so every
# session's commands are available to the others. The in-memory list (up-arrow)
# stays local to each shell; Ctrl-R merges them, see 80-third-party-fzf.bash.
# Don't rewrite HISTFILE from a single shell: that drops other sessions' commands.
if [[ "${PROMPT_COMMAND[*]:-}" != *"history -a"* ]]; then
  PROMPT_COMMAND+=$'\nhistory -a'
fi
