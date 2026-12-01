# Chief worker: your project's devcontainer image with Claude Code, tmux and an
# SSH server added. BASE_IMAGE is built from the project's devcontainer
# Dockerfile by containers/common/build-worker-base.sh.
ARG BASE_IMAGE=chief-worker-base:latest
FROM ${BASE_IMAGE}

ARG WORKER_UID=1000
USER root
ENV DEBIAN_FRONTEND=noninteractive

RUN if ! command -v apt-get >/dev/null 2>&1; then \
      echo "chief worker: this overlay supports Debian or Ubuntu based devcontainers only" >&2; exit 1; \
    fi \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl git jq openssh-client openssh-server procps tmux util-linux \
 && rm -rf /var/lib/apt/lists/*

# Use the devcontainer's own user when it has the workstation's numeric ID
# (usually "vscode" or "node"); otherwise create one.
RUN set -eu; \
    name="$(getent passwd "${WORKER_UID}" | cut -d: -f1 || true)"; \
    if [ -z "$name" ]; then name=chief; useradd -m -u "${WORKER_UID}" -s /bin/bash chief; fi; \
    echo "$name" > /etc/chief-user; \
    mkdir -p /run/sshd /etc/chief /state /chief /workspace; \
    chown "$name": /state

RUN su - "$(cat /etc/chief-user)" -s /bin/bash -c 'curl -fsSL https://claude.ai/install.sh | bash && "$HOME/.local/bin/claude" --version'

ENV CHIEF_ROLE=worker \
    CHIEF_REPO=/chief \
    CHIEF_STATE=/state \
    CLAUDE_CONFIG_DIR=/state/claude

COPY containers/common/entry-stub.sh /usr/local/bin/chief-entry
RUN chmod +x /usr/local/bin/chief-entry

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/chief-entry"]
CMD []
