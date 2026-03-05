#!/bin/sh

set -e

PORTAINER_PASSWORD="${PORTAINER_ADMIN_PASSWORD:-portainer1636}"

if [ -z "${PORTAINER_ADMIN_PASSWORD}" ]; then
    echo "Error: PORTAINER_ADMIN_PASSWORD is not set"
    exit 1
fi

echo "Starting Portainer with admin password: ${PORTAINER_PASSWORD}"
echo "With user: admin"
# Generate bcrypt hash from the plain-text password
HASH=$(htpasswd -nbB admin "${PORTAINER_ADMIN_PASSWORD}" | cut -d: -f2)

exec /opt/portainer/portainer \
    --data /data \
    --tunnel-port 8000 \
    --admin-password "${HASH}"
