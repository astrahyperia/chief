#!/usr/bin/env bash
# Runs in the worker for every SSH connection from the frontend. sshd forces
# this script whatever command was sent; the request arrives as text in
# SSH_ORIGINAL_COMMAND and is checked word by word. Nothing in it is executed.
#
#   run <thread-id> <base64 instruction>
#   status <job>
#   result <job>
#   list
set -u

# shellcheck disable=SC1091
[ -r /etc/chief/env ] && . /etc/chief/env
REPO="${CHIEF_REPO:-/chief}"
JOBS="$REPO/run/dispatch"
export PATH="$HOME/.local/bin:$REPO/containers/common:$PATH"

fail() {
  echo "dispatch: $*" >&2
  exit 1
}

read -r verb arg1 arg2 extra <<<"${SSH_ORIGINAL_COMMAND:-}"
[ -z "${extra:-}" ] || fail "too many arguments"

valid_thread() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]{0,63}$ ]]; }
valid_job() { [[ "$1" =~ ^[0-9]{8}-[0-9]{6}-[0-9]{1,6}$ ]]; }

case "${verb:-}" in
  run)
    valid_thread "${arg1:-}" || fail "thread id must be lowercase letters, digits and dashes"
    [ -f "$REPO/threads/$arg1/THREAD.md" ] || fail "no such thread: $arg1"
    [[ "${arg2:-}" =~ ^[A-Za-z0-9+/=]+$ ]] || fail "instruction is missing or not base64"
    [ "${#arg2}" -le 40000 ] || fail "instruction is too long"
    job="$(date +%Y%m%d-%H%M%S)-$RANDOM"
    dir="$JOBS/$job"
    mkdir -p "$dir" || fail "cannot create $dir"
    printf '%s' "$arg2" | base64 -d >"$dir/prompt.txt" 2>/dev/null || fail "instruction is not valid base64"
    printf '%s\n' "$arg1" >"$dir/thread"
    nohup setsid "$REPO/containers/worker/run-job.sh" "$job" >/dev/null 2>&1 </dev/null &
    echo "job $job started for thread $arg1"
    ;;
  status)
    valid_job "${arg1:-}" || fail "not a job id"
    dir="$JOBS/$arg1"
    [ -d "$dir" ] || fail "no such job"
    if [ -f "$dir/exit" ]; then
      echo "finished, exit code $(cat "$dir/exit")"
    else
      echo "running since $(cat "$dir/started" 2>/dev/null || echo unknown)"
    fi
    ;;
  result)
    valid_job "${arg1:-}" || fail "not a job id"
    dir="$JOBS/$arg1"
    [ -d "$dir" ] || fail "no such job"
    [ -f "$dir/exit" ] || { echo "still running"; exit 0; }
    echo "exit code: $(cat "$dir/exit")"
    if [ -s "$dir/result.json" ]; then
      jq -r '"session: \(.session_id // "unknown")\n\n\(.result // "(no result text)")"' "$dir/result.json" 2>/dev/null \
        || head -c 4000 "$dir/result.json"
    fi
    if [ -s "$dir/stderr.log" ]; then
      echo "--- errors ---"
      tail -n 20 "$dir/stderr.log"
    fi
    ;;
  list)
    for dir in $(ls -1d "$JOBS"/*/ 2>/dev/null | tail -n 15); do
      job="$(basename "$dir")"
      state="running"
      [ -f "$dir/exit" ] && state="exit $(cat "$dir/exit")"
      echo "$job  $(cat "$dir/thread" 2>/dev/null)  $state"
    done
    ;;
  *)
    fail "unknown request; allowed: run, status, result, list"
    ;;
esac
