#!/usr/bin/env bash
# Run a command inside a Chief container as its Claude user, with the same
# environment the Claude process has. Used by ./chief on the workstation:
#   docker exec -it chief-frontend /chief/containers/common/as-user.sh claude auth login
. /chief/containers/common/lib.sh
if [ "$#" -eq 0 ]; then
  set -- bash
fi
as_user "$@"
