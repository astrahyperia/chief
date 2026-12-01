#!/usr/bin/env bash
# Chief worker container: start as root, start the SSH server that accepts
# dispatch requests from the frontend, then run Claude Code as the project user.
set -u

. /chief/containers/common/lib.sh

USER_NAME="$(chief_user)"
prepare_state_dirs
prepare_run_dirs
printf '%s\n' "$USER_NAME" >"$CHIEF_REPO/run/ssh/worker-user"

# Environment for jobs started over SSH; sshd does not pass the container's.
cat >/etc/chief/env <<EOF
export CHIEF_ROLE=worker
export CHIEF_REPO=$CHIEF_REPO
export CHIEF_STATE=$CHIEF_STATE
export CLAUDE_CONFIG_DIR=${CLAUDE_CONFIG_DIR:-$CHIEF_STATE/claude}
export PERMISSION_MODE=${PERMISSION_MODE:-auto}
export WORKER_WORKDIR=${WORKER_WORKDIR:-/workspace}
export TZ=${TZ:-UTC}
EOF
chmod 644 /etc/chief/env

# A host key kept in the state volume, so the frontend sees the same worker
# after a rebuild.
[ -f "$CHIEF_STATE/ssh/host_ed25519" ] || ssh-keygen -q -t ed25519 -N "" -f "$CHIEF_STATE/ssh/host_ed25519"
chown root: "$CHIEF_STATE/ssh/host_ed25519" "$CHIEF_STATE/ssh/host_ed25519.pub"
chmod 600 "$CHIEF_STATE/ssh/host_ed25519"

cat >/etc/chief/sshd_config <<EOF
Port ${WORKER_SSH_PORT:-2222}
HostKey $CHIEF_STATE/ssh/host_ed25519
PidFile /run/chief-sshd.pid
AuthorizedKeysFile /etc/chief/authorized_keys
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AllowUsers $USER_NAME
AllowTcpForwarding no
X11Forwarding no
PermitTunnel no
UsePAM no
EOF

install_dispatch_key() {
  # Only the frontend's dispatch key is accepted, and it can only run the
  # dispatch script, whatever command the caller sends.
  local pub="$CHIEF_REPO/run/ssh/dispatch.pub" key
  [ -r "$pub" ] || return 0
  key="$(head -n 1 "$pub")"
  case "$key" in
    ssh-ed25519\ *) ;;
    *) return 0 ;;
  esac
  printf 'command="%s",no-port-forwarding,no-agent-forwarding,no-X11-forwarding,no-pty %s\n' \
    "$CHIEF_REPO/containers/worker/dispatch-server.sh" "$key" >/etc/chief/authorized_keys.new
  chmod 644 /etc/chief/authorized_keys.new
  mv /etc/chief/authorized_keys.new /etc/chief/authorized_keys
}

# With PAM off, sshd refuses accounts whose password is locked ("!"), which is
# how useradd creates them. "*" means "no password can match" without the lock.
usermod -p '*' "$USER_NAME" 2>/dev/null || true
mkdir -p /run/sshd

install_dispatch_key
"$(command -v sshd)" -f /etc/chief/sshd_config -e 2>>"$CHIEF_REPO/run/logs/worker-sshd.log" || \
  status_note "ssh-worker" "PROBLEM: the SSH server did not start; see run/logs/worker-sshd.log"

# The frontend may create its key after this container starts.
(while true; do sleep 60; install_dispatch_key; done) &

chief_export_env
uid="$(id -u "$USER_NAME")"
gid="$(id -g "$USER_NAME")"
exec setpriv --reuid="$uid" --regid="$gid" --init-groups "$CHIEF_REPO/containers/common/run-claude.sh"
