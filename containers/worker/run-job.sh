#!/usr/bin/env bash
# One headless Claude Code job in the worker, started by dispatch-server.sh.
# Nobody can answer prompts during the run, so anything that would prompt is
# denied and the job is told to record the question in the thread instead.
set -u

# shellcheck disable=SC1091
[ -r /etc/chief/env ] && . /etc/chief/env
REPO="${CHIEF_REPO:-/chief}"
export PATH="$HOME/.local/bin:$REPO/containers/common:$PATH"

job="$1"
dir="$REPO/run/dispatch/$job"
thread="$(cat "$dir/thread")"
export CHIEF_THREAD_ID="$thread"
date '+%F %T' >"$dir/started"

preamble="You are a working session for the thread '$thread'. Its state file is \
$REPO/threads/$thread/THREAD.md and the standing procedure is $REPO/threads/CLAUDE.md. \
Read both before anything else. When you finish, update the state file and append a line \
to $REPO/threads/$thread/LOG.md, as the procedure says. Nobody is available to answer \
questions during this run. If you are blocked, write the question into waiting_on_owner \
in the state file, set status to waiting-on-owner, and stop."

cd "${WORKER_WORKDIR:-/workspace}" || { echo 1 >"$dir/exit"; exit 1; }

claude -p "$(cat "$dir/prompt.txt")" \
  --append-system-prompt "$preamble" \
  --add-dir "$REPO/threads" \
  --name "dispatch-$thread-$job" \
  --permission-mode "${PERMISSION_MODE:-auto}" \
  --permission-prompts none \
  --output-format json \
  >"$dir/result.json" 2>"$dir/stderr.log"
echo $? >"$dir/exit"

touch "$REPO/run/sync-now" 2>/dev/null
