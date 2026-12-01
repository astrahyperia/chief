#!/usr/bin/env bash
# Claude Code hook for SessionEnd.
# Appends the session ID to the thread's LOG.md and asks for a commit.
#
# The thread is found from the session's folder (threads/<id>/...) or, for a
# dispatched job in the worker, from CHIEF_THREAD_ID. A session that is not
# working a thread only triggers the commit. Prints nothing; always succeeds.
REPO="${CHIEF_REPO:-/chief}"
input="$(cat 2>/dev/null)"

session="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
reason="$(printf '%s' "$input" | jq -r '.reason // "ended"' 2>/dev/null)"

thread=""
case "$cwd" in
  "$REPO"/threads/*)
    rest="${cwd#"$REPO"/threads/}"
    thread="${rest%%/*}"
    ;;
esac
[ -z "$thread" ] && thread="${CHIEF_THREAD_ID:-}"

if [ -n "$thread" ] && [ -n "$session" ] && [ -f "$REPO/threads/$thread/THREAD.md" ]; then
  case "$thread" in
    _* | *[!a-z0-9-]*) ;;
    *)
      printf -- '- %s · %s session %s ended (%s)\n' \
        "$(date '+%F %H:%M')" "${CHIEF_ROLE:-agent}" "$session" "$reason" \
        >>"$REPO/threads/$thread/LOG.md" 2>/dev/null
      ;;
  esac
fi

mkdir -p "$REPO/run" 2>/dev/null
touch "$REPO/run/sync-now" 2>/dev/null
exit 0
