#!/usr/bin/env bash
# Baked into the frontend and worker images. Everything else runs from the
# mounted repository, so script changes need a restart, not a rebuild.
role="${CHIEF_ROLE:-frontend}"
script="/chief/containers/$role/entrypoint.sh"
if [ -x "$script" ]; then
  exec "$script" "$@"
fi
echo "chief: $script not found or not executable." >&2
echo "chief: the repository must be mounted at /chief. Start the containers with ./chief up." >&2
sleep 60
exit 1
