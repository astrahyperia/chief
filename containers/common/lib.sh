#!/usr/bin/env bash
# Shared helpers for the Chief container scripts. Source this file.

CHIEF_REPO="${CHIEF_REPO:-/chief}"
CHIEF_STATE="${CHIEF_STATE:-/state}"
CHIEF_ROLE="${CHIEF_ROLE:-frontend}"
STATUS_DIR="$CHIEF_REPO/run/status"

# The unprivileged user that runs Claude Code in this container.
chief_user() {
  if [ -n "${CHIEF_USER:-}" ]; then
    printf '%s' "$CHIEF_USER"
  elif [ -r /etc/chief-user ]; then
    cat /etc/chief-user
  else
    printf 'chief'
  fi
}

chief_home() {
  getent passwd "$(chief_user)" | cut -d: -f6
}

# Environment every Claude process needs, whoever starts it.
chief_export_env() {
  local home
  home="$(chief_home)"
  export HOME="$home"
  export USER
  USER="$(chief_user)"
  export LOGNAME="$USER"
  export CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$CHIEF_STATE/claude}"
  export CHIEF_REPO CHIEF_STATE CHIEF_ROLE
  case ":$PATH:" in
    *":$home/.local/bin:"*) ;;
    *) export PATH="$home/.local/bin:$CHIEF_REPO/containers/common:$PATH" ;;
  esac
}

# Run a command as the Claude user. If we already are that user, just run it.
as_user() {
  local user uid gid
  user="$(chief_user)"
  if [ "$(id -u)" != "0" ]; then
    (chief_export_env && "$@")
    return
  fi
  uid="$(id -u "$user")"
  gid="$(id -g "$user")"
  (chief_export_env && exec setpriv --reuid="$uid" --regid="$gid" --init-groups "$@")
}

status_note() {
  # status_note <name> <text>   ->  run/status/<name>.txt, read by the dashboard
  mkdir -p "$STATUS_DIR" 2>/dev/null
  printf '%s %s\n' "$(date '+%F %H:%M')" "$2" >"$STATUS_DIR/$1.txt" 2>/dev/null
}

# Create the runtime folders and hand them to the Claude user.
prepare_run_dirs() {
  local user
  user="$(chief_user)"
  mkdir -p "$CHIEF_REPO/run/requests/done" "$CHIEF_REPO/run/status" "$CHIEF_REPO/run/ssh" \
    "$CHIEF_REPO/run/dispatch" "$CHIEF_REPO/run/www" "$CHIEF_REPO/run/logs"
  if [ "$(id -u)" = "0" ]; then
    chown "$user": "$CHIEF_REPO/run" "$CHIEF_REPO/run/requests" "$CHIEF_REPO/run/requests/done" \
      "$CHIEF_REPO/run/status" "$CHIEF_REPO/run/ssh" "$CHIEF_REPO/run/dispatch" \
      "$CHIEF_REPO/run/www" "$CHIEF_REPO/run/logs" 2>/dev/null || true
  fi
}

prepare_state_dirs() {
  local user
  user="$(chief_user)"
  mkdir -p "$CHIEF_STATE/claude" "$CHIEF_STATE/ssh"
  chmod 700 "$CHIEF_STATE/ssh"
  if [ "$(id -u)" = "0" ]; then
    chown -R "$user": "$CHIEF_STATE"
  fi
}
