#!/usr/bin/env bash
# Keep a Claude Code Remote Control server running in this container.
# Runs as the unprivileged Claude user, as the container's main process.
#
#   1. apply the tracked settings from config/claude/settings.json
#   2. check for Claude Code updates
#   3. wait until someone has logged in (./chief login <service>)
#   4. run `claude remote-control` inside tmux and restart it whenever it exits
#
# tmux gives the server a real terminal, so the one-time prompts (trust this
# folder, enable Remote Control) can be answered with ./chief attach <service>.
set -u

. /chief/containers/common/lib.sh
chief_export_env

ROLE="$CHIEF_ROLE"
case "$ROLE" in
  frontend) WORKDIR="$CHIEF_REPO/threads" ;;
  *) WORKDIR="${WORKER_WORKDIR:-/workspace}" ;;
esac
RC_NAME="${RC_NAME:-chief-$ROLE}"
RC_NAME="${RC_NAME//[^A-Za-z0-9 ._-]/}"   # the name is placed inside a quoted command
WANTED_MODE="${PERMISSION_MODE:-auto}"
FALLBACK_MODE="${FALLBACK_PERMISSION_MODE:-acceptEdits}"
CAPACITY="${RC_CAPACITY:-8}"
SESSION=chief
LOG="$CHIEF_REPO/run/logs/claude-$ROLE.log"
TRACKED_SETTINGS="$CHIEF_REPO/config/claude/settings.json"

mode="$WANTED_MODE"
mode_note=""

apply_settings() {
  # The tracked file is the source of truth. Only the permission mode is
  # filled in here, so one file serves both containers.
  mkdir -p "$CLAUDE_CONFIG_DIR"
  if [ ! -f "$TRACKED_SETTINGS" ]; then
    status_note "claude-$ROLE" "PROBLEM: $TRACKED_SETTINGS is missing"
    return
  fi
  if jq --arg m "$mode" '.permissions.defaultMode = $m' "$TRACKED_SETTINGS" \
    >"$CLAUDE_CONFIG_DIR/settings.json.new" 2>/dev/null; then
    mv "$CLAUDE_CONFIG_DIR/settings.json.new" "$CLAUDE_CONFIG_DIR/settings.json"
  else
    rm -f "$CLAUDE_CONFIG_DIR/settings.json.new"
    status_note "claude-$ROLE" "PROBLEM: config/claude/settings.json is not valid JSON; keeping the previous settings"
  fi
}

update_claude() {
  status_note "claude-$ROLE" "checking for Claude Code updates"
  timeout 600 claude update >>"$LOG" 2>&1 || echo "$(date '+%F %T') update check failed or timed out" >>"$LOG"
}

record_auth() {
  local json method expires
  if json="$(claude auth status 2>/dev/null)"; then
    method="$(printf '%s' "$json" | jq -r '.authMethod // "unknown"' 2>/dev/null)"
    expires="$(printf '%s' "$json" | jq -r '.loginExpiresAt // "not reported"' 2>/dev/null)"
    status_note "auth-$ROLE" "logged in ($method); login expires: $expires"
    if [ "$method" != "claude.ai" ]; then
      status_note "auth-$ROLE" "PROBLEM: logged in with '$method'. Remote Control needs a plan login: ./chief login $ROLE"
    fi
    return 0
  fi
  status_note "auth-$ROLE" "LOGIN NEEDED: run ./chief login $ROLE on the workstation"
  return 1
}

wait_for_login() {
  until record_auth; do
    status_note "claude-$ROLE" "waiting for login"
    sleep 15
  done
}

pane_text() {
  tmux capture-pane -p -t "$SESSION" 2>/dev/null
}

watch_pane() {
  local text url
  text="$(pane_text)"
  if printf '%s' "$text" | grep -Eq 'Enable Remote Control\?|Trust .*\? \[y/N\]|Paste code here'; then
    status_note "claude-$ROLE" "WAITING FOR YOU: a first-run question is open. Run ./chief attach $ROLE"
    return
  fi
  url="$(printf '%s' "$text" | grep -Eo 'https://claude\.ai/code[^[:space:]]*' | tail -n 1)"
  if [ -n "$url" ]; then
    status_note "claude-$ROLE" "Remote Control running as '$RC_NAME' in $mode mode$mode_note"
  else
    status_note "claude-$ROLE" "Remote Control starting as '$RC_NAME' in $mode mode$mode_note"
  fi
}

mkdir -p "$(dirname "$LOG")"
cd "$WORKDIR" 2>/dev/null || {
  status_note "claude-$ROLE" "PROBLEM: work folder $WORKDIR does not exist"
  sleep 60
  exit 1
}

apply_settings
update_claude
wait_for_login

quick_fails=0
while true; do
  apply_settings
  tmux kill-session -t "$SESSION" 2>/dev/null
  started="$(date +%s)"
  # The short sleep lets pipe-pane attach first, so a startup error reaches the log.
  cmd="sleep 1; claude remote-control --name '$RC_NAME' --spawn same-dir --capacity $CAPACITY --permission-mode $mode"
  cmd="$cmd; echo \"[remote-control exited with code \$?]\"; sleep 2"
  tmux new-session -d -s "$SESSION" -x 120 -y 40 -c "$WORKDIR" "$cmd"
  tmux pipe-pane -t "$SESSION" -o "cat >> '$LOG'" 2>/dev/null
  echo "$(date '+%F %T') started remote-control ($RC_NAME, mode $mode)" >>"$LOG"

  ticks=0
  while tmux has-session -t "$SESSION" 2>/dev/null; do
    sleep 5
    ticks=$((ticks + 1))
    [ $((ticks % 6)) -eq 1 ] && watch_pane
    [ $((ticks % 720)) -eq 0 ] && record_auth
  done

  ran=$(($(date +%s) - started))
  echo "$(date '+%F %T') remote-control exited after ${ran}s" >>"$LOG"

  if ! record_auth; then
    wait_for_login
    quick_fails=0
    continue
  fi

  if [ "$ran" -lt 45 ]; then
    quick_fails=$((quick_fails + 1))
  else
    quick_fails=0
  fi

  # An unsupported permission mode stops the server at startup. Fall back once.
  if [ "$quick_fails" -ge 2 ] && [ "$mode" = "$WANTED_MODE" ] && [ "$mode" != "$FALLBACK_MODE" ]; then
    mode="$FALLBACK_MODE"
    mode_note=" (fell back from $WANTED_MODE; see run/logs/claude-$ROLE.log)"
    quick_fails=0
    continue
  fi

  if [ "$quick_fails" -ge 4 ]; then
    status_note "claude-$ROLE" "PROBLEM: Remote Control keeps exiting. Read run/logs/claude-$ROLE.log, then ./chief attach $ROLE"
    sleep 120
  else
    status_note "claude-$ROLE" "Remote Control exited; restarting"
    sleep 5
  fi
done
