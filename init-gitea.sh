#!/usr/bin/env bash

set -euo pipefail

echo '==== BEGIN GITEA CONFIGURATION ===='

# Wait for gitea to be ready
while ! curl -s http://${GITEA_HOST} > /dev/null; do
    echo "Waiting for Gitea to be ready..."
    sleep 2
done

# Wait for installation to complete (check for INSTALL_LOCK)
while [ ! -f /data/gitea/conf/app.ini ] || ! grep -q "INSTALL_LOCK = true" /data/gitea/conf/app.ini; do
    echo "Waiting for Gitea installation to complete..."
    sleep 2
done

# Check if admin user exists
if ! gitea --config /data/gitea/conf/app.ini admin user list --admin | grep -q "${GITEA_ADMIN_USERNAME}"; then
    echo "Creating admin user..."
    gitea --config /data/gitea/conf/app.ini admin user create --admin \
        --username "${GITEA_ADMIN_USERNAME}" \
        --password "${GITEA_ADMIN_PASSWORD}" \
        --email "${GITEA_ADMIN_EMAIL}" \
        --must-change-password=false
    echo "Admin user created successfully"
else
    echo "Admin user already exists"
fi

echo '==== END GITEA CONFIGURATION ====' 