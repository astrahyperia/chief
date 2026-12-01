# Chief supervisor: Docker CLI plus a small shell script. No model, no Claude.
FROM docker:cli

RUN apk add --no-cache bash coreutils findutils tzdata \
 && (docker compose version >/dev/null 2>&1 || apk add --no-cache docker-cli-compose) \
 && (docker buildx version >/dev/null 2>&1 || apk add --no-cache docker-cli-buildx) \
 && docker compose version

# The script runs from the mounted repository so changes need no rebuild.
# This copy is the fallback if the mount is missing.
COPY containers/supervisor/supervisor.sh /opt/chief/supervisor.sh
RUN chmod +x /opt/chief/supervisor.sh

CMD ["bash", "-c", "if [ -x /chief/containers/supervisor/supervisor.sh ]; then exec /chief/containers/supervisor/supervisor.sh; else exec /opt/chief/supervisor.sh; fi"]
