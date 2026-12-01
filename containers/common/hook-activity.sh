#!/usr/bin/env bash
# Claude Code hook for UserPromptSubmit and Stop.
# Marks this container as recently active so the supervisor does not restart
# it at night in the middle of work. Prints nothing and always succeeds.
cat >/dev/null 2>&1
dir="${CHIEF_REPO:-/chief}/run/status"
mkdir -p "$dir" 2>/dev/null
touch "$dir/activity-${CHIEF_ROLE:-frontend}" 2>/dev/null
exit 0
