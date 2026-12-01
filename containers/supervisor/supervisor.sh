#!/usr/bin/env bash
# Chief supervisor: the only container with the Docker socket.
#
# It runs no model and holds no Claude login. It does three things:
#   1. acts on request files written by `chief-request`
#        restart <frontend|worker>, rebuild <frontend|worker>, status
#   2. restarts idle Claude containers once a night so updates land
#   3. logs what it did to run/supervisor.log
#
# Request files are treated as data: one line, split into words, each word
# checked against a fixed list. Nothing from a request is ever executed.
set -u

REPO=/chief
REQ="$REPO/run/requests"
DONE="$REQ/done"
STATUS_DIR="$REPO/run/status"
LOG="$REPO/run/supervisor.log"
PROJECT_NAME="${COMPOSE_PROJECT_NAME:-chief}"
QUIET_HOUR="${QUIET_HOUR:-4}"
IDLE_MINUTES="${IDLE_MINUTES:-30}"

mkdir -p "$REQ" "$DONE" "$STATUS_DIR" "$REPO/run/supervisor"

# This container runs as root; hand what it writes to the workstation user so
# the other containers and you can read and clean it up.
own() {
  chown "${HOST_UID:-1000}:${HOST_GID:-1000}" "$@" 2>/dev/null || true
}
own "$REPO/run" "$REQ" "$DONE" "$STATUS_DIR" "$REPO/run/supervisor"

log() {
  local line
  line="$(date '+%F %T') $*"
  echo "$line"
  echo "$line" >>"$LOG"
  own "$LOG"
}

# Bind mounts are resolved by the Docker engine, not by this container. On
# Docker Desktop the engine sees the repository under a different path than the
# one used on the workstation. So we ask the engine where OUR mounts come from
# and hand those paths to compose.
mount_source() {
  docker inspect chief-supervisor \
    --format "{{range .Mounts}}{{if eq .Destination \"$1\"}}{{.Source}}{{end}}{{end}}" 2>/dev/null
}

CHIEF_DIR="$(mount_source /chief)"
export CHIEF_DIR
if [ -z "$CHIEF_DIR" ]; then
  log "WARNING: could not find the engine-side path of /chief; rebuilds will fail. Use './chief rebuild' on the workstation instead."
fi

WORKER_ENABLED=0
project_source="$(mount_source /project)"
if [ -n "$project_source" ] && [ -d /project ] && [ "${WORKER_ENABLED_HINT:-0}" = "1" ]; then
  WORKER_ENABLED=1
  export PROJECT_DIR="$project_source"   # engine-side path, for compose mounts
  export PROJECT_BUILD_DIR=/project      # path inside this container, for builds
fi

compose() {
  local profile=()
  [ "$WORKER_ENABLED" = "1" ] && profile=(--profile worker)
  docker compose -p "$PROJECT_NAME" --project-directory "$REPO" \
    -f "$REPO/docker-compose.yml" --env-file "$REPO/.env" "${profile[@]}" "$@"
}

service_ok() {
  case "$1" in
    frontend) return 0 ;;
    worker) [ "$WORKER_ENABLED" = "1" ] ;;
    *) return 1 ;;
  esac
}

do_restart() {
  docker restart "chief-$1" 2>&1
}

do_rebuild() {
  local service="$1"
  if [ -z "$CHIEF_DIR" ]; then
    echo "cannot rebuild: engine-side path of /chief unknown"
    return 1
  fi
  if [ "$service" = "worker" ]; then
    "$REPO/containers/common/build-worker-base.sh" 2>&1 || return 1
  fi
  compose up -d --build --no-deps "$service" 2>&1
}

do_status() {
  docker ps -a --filter "name=chief-" --format '{{.Names}}\t{{.Status}}\t{{.Image}}' 2>&1
}

handle_request() {
  local file="$1" base verb service who rc=0 out
  base="$(basename "$file" .req)"
  read -r verb service who _ <"$file" || true
  rm -f "$file"
  verb="${verb:-}"
  service="${service:-}"
  who="${who:-unknown}"

  case "$verb" in
    restart | rebuild)
      if ! service_ok "$service"; then
        log "REJECTED $verb '$service' from $who: unknown or disabled service"
        echo "rejected: unknown or disabled service" >"$DONE/$base.result"
        return
      fi
      log "$verb $service requested by $who"
      out="$("do_$verb" "$service")" || rc=$?
      ;;
    status)
      out="$(do_status)" || rc=$?
      ;;
    *)
      log "REJECTED unknown verb from $who"
      echo "rejected: unknown verb" >"$DONE/$base.result"
      return
      ;;
  esac

  {
    echo "verb: $verb"
    echo "service: $service"
    echo "exit: $rc"
    echo "finished: $(date '+%F %T')"
    echo "---"
    echo "$out" | tail -n 60
  } >"$DONE/$base.result"
  own "$DONE/$base.result"
  if [ "$rc" -eq 0 ]; then
    log "$verb $service finished"
  else
    log "$verb $service FAILED (exit $rc); see run/requests/done/$base.result"
  fi
}

is_idle() {
  # Hooks in each Claude container touch this file at the start and end of
  # every turn. No file means no activity since the container started.
  local stamp="$STATUS_DIR/activity-$1" now last
  [ -e "$stamp" ] || return 0
  now="$(date +%s)"
  last="$(stat -c %Y "$stamp" 2>/dev/null || echo 0)"
  [ $((now - last)) -ge $((IDLE_MINUTES * 60)) ]
}

nightly() {
  local hour today service marker
  hour="$(date +%-H)"
  today="$(date +%F)"
  case "$QUIET_HOUR" in
    [0-9] | 1[0-9] | 2[0-3]) ;;
    *) return 0 ;; # not an hour of the day: nightly restarts are off
  esac
  # Try from the quiet hour for three hours, then give up until tomorrow.
  local offset=$((((hour - QUIET_HOUR) % 24 + 24) % 24))
  [ "$offset" -lt 3 ] || return 0
  for service in frontend worker; do
    service_ok "$service" || continue
    marker="$REPO/run/supervisor/nightly-$today-$service"
    [ -e "$marker" ] && continue
    docker inspect "chief-$service" >/dev/null 2>&1 || continue
    if is_idle "$service"; then
      log "nightly restart of $service"
      docker restart "chief-$service" >/dev/null 2>&1 || log "nightly restart of $service FAILED"
      touch "$marker"
    fi
  done
  find "$REPO/run/supervisor" -name 'nightly-*' -mtime +7 -delete 2>/dev/null
  find "$DONE" -name '*.result' -mtime +14 -delete 2>/dev/null
}

log "supervisor started (project=$PROJECT_NAME worker=$WORKER_ENABLED quiet_hour=$QUIET_HOUR chief_dir=${CHIEF_DIR:-unknown})"

tick=0
while true; do
  for file in "$REQ"/*.req; do
    [ -e "$file" ] || continue
    handle_request "$file"
  done
  if [ $((tick % 30)) -eq 0 ]; then
    nightly
    do_status >"$STATUS_DIR/containers.list" 2>/dev/null || true
    own "$STATUS_DIR/containers.list"
  fi
  tick=$((tick + 1))
  sleep 10
done
