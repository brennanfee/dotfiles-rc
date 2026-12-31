#!/usr/bin/env bash
# shellcheck disable=SC2139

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

dck_cmd=""
if command_exists podman; then
  dck_cmd="podman"
elif command_exists docker; then
  dck_cmd="docker"
fi

if [[ "${dck_cmd}" == "" ]]; then
  return
fi

function compose_check_command {
  if [[ ! -f docker-compose.yml ]]; then
    echo "Error: no docker-compose.yml in '$(pwd)'. You're not in a folder where a docker compose command can be run." >&2
    return 1
  fi

  sub=$1
  shift 1

  "$dck_cmd" compose "${sub}" "$@"
}

alias ds="$dck_cmd ps"
alias dcd="compose_check_command down"
alias dcu="compose_check_command up -d --pull always --remove-orphans"
alias dcr="compose_check_command up -d --pull always --remove-orphans"
alias dcp="compose_check_command pull"
alias dprune="$dck_cmd image prune"
