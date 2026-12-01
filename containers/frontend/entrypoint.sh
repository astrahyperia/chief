#!/usr/bin/env bash
# Chief frontend container: start as root, set things up, then run everything
# as the unprivileged user.
#
# Background helpers (none of them runs a model):
#   git-sync.sh        commits and pushes the repository
#   build_index.py     regenerates the dashboard every minute
#   serve.py           serves the dashboard page behind a password
# Main process:
#   run-claude.sh      keeps `claude remote-control` running in tmux
set -u

. /chief/containers/common/lib.sh

prepare_state_dirs
prepare_run_dirs

# Keys: one for git (paste its public half into Gitea and GitHub as a deploy
# key with write access), one for starting jobs in the worker over SSH.
as_user bash -c '
  set -e
  [ -f "$CHIEF_STATE/ssh/id_chief" ] || ssh-keygen -q -t ed25519 -N "" -C "chief-git@$(hostname)" -f "$CHIEF_STATE/ssh/id_chief"
  [ -f "$CHIEF_STATE/ssh/id_dispatch" ] || ssh-keygen -q -t ed25519 -N "" -C "chief-dispatch@$(hostname)" -f "$CHIEF_STATE/ssh/id_dispatch"
  cp "$CHIEF_STATE/ssh/id_chief.pub" "$CHIEF_REPO/run/ssh/git.pub"
  cp "$CHIEF_STATE/ssh/id_dispatch.pub" "$CHIEF_REPO/run/ssh/dispatch.pub"
'

as_user git config --global user.name "${CHIEF_GIT_NAME:-Chief}"
as_user git config --global user.email "${CHIEF_GIT_EMAIL:-chief@localhost}"
as_user git config --global --add safe.directory "$CHIEF_REPO"
as_user git config --global pull.rebase true

as_user "$CHIEF_REPO/containers/common/git-sync.sh" loop &

as_user bash -c '
  cd "$CHIEF_REPO"
  while true; do
    python3 dashboard/build_index.py --threads threads --status-dir run/status --out-html run/www/index.html \
      2>>run/logs/dashboard.log
    sleep 60
  done
' &

as_user bash -c '
  cd "$CHIEF_REPO"
  DASHBOARD_ROOT=run/www exec python3 dashboard/serve.py 2>>run/logs/dashboard.log
' &

chief_export_env
uid="$(id -u "$(chief_user)")"
gid="$(id -g "$(chief_user)")"
exec setpriv --reuid="$uid" --regid="$gid" --init-groups "$CHIEF_REPO/containers/common/run-claude.sh"
