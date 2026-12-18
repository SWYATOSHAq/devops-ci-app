#!/usr/bin/env bash
set -Eeuo pipefail

image=${1:?Usage: deploy-vm.sh IMAGE}
container=devops-ci-app
host_port=5000
container_port=5000
health_url="http://127.0.0.1:${host_port}/health"
health_file=$(mktemp)

previous_image=$(docker inspect --format '{{.Config.Image}}' "$container" 2>/dev/null || true)

rollback() {
  status=$?
  rm -f "$health_file"
  if [[ $status -ne 0 ]]; then
    echo "Deployment failed; restoring the previous container." >&2
    docker rm -f "$container" >/dev/null 2>&1 || true
    if [[ -n "$previous_image" ]]; then
      docker run -d --name "$container" --restart unless-stopped \
        -p "127.0.0.1:${host_port}:${container_port}" "$previous_image" || true
    fi
  fi
  exit "$status"
}
trap rollback EXIT

docker rm -f "$container" >/dev/null 2>&1 || true
docker run -d --name "$container" --restart unless-stopped \
  -p "127.0.0.1:${host_port}:${container_port}" "$image"

for attempt in {1..30}; do
  if curl --fail --silent --max-time 2 "$health_url" --output "$health_file"; then
    if python3 -c 'import json, sys; assert json.load(open(sys.argv[1])) == {"status": "ok"}' "$health_file"; then
      echo "Deployed $image; /health is healthy."
      rm -f "$health_file"
      trap - EXIT
      exit 0
    fi
  fi
  sleep 2
done

docker logs "$container" >&2 || true
echo "Health check failed after 60 seconds." >&2
exit 1
