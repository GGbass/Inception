#!/bin/sh

set -e

PORTAINER_USER="${PORTAINER_ADMIN_USER:-admin}"
PORTAINER_PASSWORD="${PORTAINER_ADMIN_PASSWORD:-portainer1636!}"

if [ -z "${PORTAINER_ADMIN_PASSWORD}" ]; then
    echo "Error: PORTAINER_ADMIN_PASSWORD is not set"
    exit 1
fi

echo "Starting Portainer..."
/opt/portainer/portainer \
    --data /data \
    --tunnel-port 8000 \
    --host unix:///var/run/docker.sock &

PORTAINER_PID=$!

echo "Waiting for Portainer API to be ready..."
until curl -s http://localhost:9000/api/status > /dev/null 2>&1; do
    sleep 1
done

# Initialize admin user with custom username (silently skipped if already initialized)
echo "Setting up admin user: ${PORTAINER_USER}"
curl -s -X POST http://localhost:9000/api/users/admin/init \
    -H "Content-Type: application/json" \
    -d "{\"Username\":\"${PORTAINER_USER}\",\"Password\":\"${PORTAINER_PASSWORD}\"}" || true

echo "Portainer is ready."
wait $PORTAINER_PID

