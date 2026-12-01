#!/usr/bin/env bash
# Build the worker's base image from the coding project's devcontainer Dockerfile.
#
# Used by ./chief on the workstation and by the supervisor container, so it
# takes every path from the environment and falls back to .env.
#
#   PROJECT_BUILD_DIR        path to the project as seen by whoever runs this
#   DEVCONTAINER_DOCKERFILE  relative to the project (default .devcontainer/Dockerfile)
#   DEVCONTAINER_CONTEXT     relative to the project (default .devcontainer)
#   WORKER_BASE_IMAGE        tag to produce (default chief-worker-base:latest)
#   WORKER_BASE_PREBUILT     set to 1 to skip: you built or pulled the base yourself
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"

env_get() {
  # Read KEY=value from .env without executing anything in it.
  local key="$1" line
  [ -f "$REPO/.env" ] || return 0
  line="$(grep -E "^${key}=" "$REPO/.env" | tail -n 1 || true)"
  line="${line#*=}"
  line="${line%\"}"
  line="${line#\"}"
  printf '%s' "$line"
}

project="${PROJECT_BUILD_DIR:-$(env_get PROJECT_DIR)}"
dockerfile="${DEVCONTAINER_DOCKERFILE:-$(env_get DEVCONTAINER_DOCKERFILE)}"
context="${DEVCONTAINER_CONTEXT:-$(env_get DEVCONTAINER_CONTEXT)}"
image="${WORKER_BASE_IMAGE:-$(env_get WORKER_BASE_IMAGE)}"
prebuilt="${WORKER_BASE_PREBUILT:-$(env_get WORKER_BASE_PREBUILT)}"

dockerfile="${dockerfile:-.devcontainer/Dockerfile}"
context="${context:-.devcontainer}"
image="${image:-chief-worker-base:latest}"

if [ "${prebuilt:-0}" = "1" ]; then
  echo "worker base: using prebuilt image $image"
  docker image inspect "$image" >/dev/null 2>&1 || {
    echo "worker base: image $image not found; build or pull it first" >&2
    exit 1
  }
  exit 0
fi

if [ -z "$project" ] || [ ! -d "$project" ]; then
  echo "worker base: project folder not found (PROJECT_DIR='$project')" >&2
  exit 1
fi
if [ ! -f "$project/$dockerfile" ]; then
  echo "worker base: no Dockerfile at $project/$dockerfile" >&2
  echo "Set DEVCONTAINER_DOCKERFILE and DEVCONTAINER_CONTEXT in .env to match the 'build' section of devcontainer.json." >&2
  exit 1
fi

echo "worker base: building $image from $project/$dockerfile (context $project/$context)"
docker build -t "$image" -f "$project/$dockerfile" "$project/$context"
