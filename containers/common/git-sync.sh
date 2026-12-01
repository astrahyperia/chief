#!/usr/bin/env bash
# Commit and push the Chief repository.
#
# Runs in the frontend container only, so there is one committer.
#   git-sync.sh loop   commit and push every SYNC_INTERVAL seconds if anything
#                      changed, or at once when run/sync-now appears
#   git-sync.sh once   do it one time and exit
set -u

REPO="${CHIEF_REPO:-/chief}"
INTERVAL="${SYNC_INTERVAL:-300}"
STATUS_DIR="$REPO/run/status"
STATUS="$STATUS_DIR/sync.txt"
KEY="${CHIEF_STATE:-/state}/ssh/id_chief"
KNOWN="${CHIEF_STATE:-/state}/ssh/known_hosts"

export GIT_SSH_COMMAND="ssh -i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$KNOWN -o ConnectTimeout=15"

note() {
  mkdir -p "$STATUS_DIR"
  printf '%s %s\n' "$(date '+%F %H:%M')" "$*" >"$STATUS"
}

sync_once() {
  cd "$REPO" || return 1
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    note "not a git repository yet; run ./chief setup on the workstation"
    return 0
  fi

  if [ -n "$(git status --porcelain)" ]; then
    if ! { git add -A && git commit -q -m "chief: autosave $(date '+%F %H:%M')"; }; then
      note "commit failed; see 'git status' in the container"
      return 1
    fi
  fi

  local branch remotes remote errfile problems="" pushed=""
  branch="$(git symbolic-ref --short HEAD 2>/dev/null || echo main)"
  remotes="$(git remote)"
  if [ -z "$remotes" ]; then
    note "committed locally; no remotes configured"
    return 0
  fi
  errfile="$(mktemp)"

  for remote in $remotes; do
    # Bring in edits made on the remote (for example in the Gitea web page).
    # A fetch fails on an empty remote before the first push; that is fine.
    if git fetch -q "$remote" "$branch" 2>/dev/null; then
      if ! git merge-base --is-ancestor FETCH_HEAD HEAD 2>/dev/null; then
        if ! git rebase -q FETCH_HEAD >/dev/null 2>"$errfile"; then
          git rebase --abort 2>/dev/null
          # Stop here: pushing to the other remote now would make the two diverge.
          problems="$problems conflict-with-$remote(resolve-by-hand-in-the-container)"
          break
        fi
      fi
    fi
    if git push -q "$remote" "$branch" 2>"$errfile"; then
      pushed="$pushed $remote"
    else
      problems="$problems push-to-$remote-failed($(tr '\n' ' ' <"$errfile" | cut -c1-120))"
    fi
  done
  rm -f "$errfile"

  if [ -n "$problems" ]; then
    note "PROBLEM:$problems; pushed:${pushed:- none}"
    return 1
  fi
  note "ok; pushed:$pushed"
}

case "${1:-loop}" in
  once)
    sync_once
    ;;
  loop)
    waited=0
    while true; do
      if [ -e "$REPO/run/sync-now" ] || [ "$waited" -ge "$INTERVAL" ]; then
        rm -f "$REPO/run/sync-now"
        sync_once
        waited=0
      fi
      sleep 5
      waited=$((waited + 5))
    done
    ;;
  *)
    echo "usage: git-sync.sh [loop|once]" >&2
    exit 2
    ;;
esac
