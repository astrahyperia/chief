# Chief frontend: Claude Code plus the small tools its scripts need.
# The scripts themselves run from the mounted repository at /chief.
FROM debian:bookworm-slim

ARG HOST_UID=1000
ARG HOST_GID=1000
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl git jq less openssh-client procps python3 tmux tzdata util-linux \
 && rm -rf /var/lib/apt/lists/*

# The container user has the same numeric ID as the workstation user, so files
# in the mounted repository keep sensible ownership.
RUN (getent group "${HOST_GID}" >/dev/null || groupadd -g "${HOST_GID}" chief) \
 && useradd -m -u "${HOST_UID}" -g "${HOST_GID}" -s /bin/bash chief \
 && mkdir -p /state /chief \
 && chown chief: /state

USER chief
RUN curl -fsSL https://claude.ai/install.sh | bash \
 && /home/chief/.local/bin/claude --version

USER root
ENV CHIEF_ROLE=frontend \
    CHIEF_USER=chief \
    CHIEF_REPO=/chief \
    CHIEF_STATE=/state \
    CLAUDE_CONFIG_DIR=/state/claude \
    PATH=/home/chief/.local/bin:/chief/containers/common:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

COPY containers/common/entry-stub.sh /usr/local/bin/chief-entry
RUN chmod +x /usr/local/bin/chief-entry

WORKDIR /chief
ENTRYPOINT ["/usr/local/bin/chief-entry"]
