#!/bin/sh
# Release a new version of the app. The new container gets a new address.
set -e
cd "$(dirname "$0")"
# shellcheck source=/dev/null
. ./.env
RELEASE=$((RELEASE + 1))
printf 'RELEASE=%s\nAPP_IP=10.203.104.%s\n' "$RELEASE" "$((20 + RELEASE))" >.env
docker compose -p lab-nginx-502-after-deploy up -d --no-deps app
echo "Released version $RELEASE"
