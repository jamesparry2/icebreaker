#!/bin/bash
# Starts LavinMQ with an admin user from $BROKER_ADMIN_USER (default admin)
# and $BROKER_ADMIN_PASSWORD, instead of the image's guest:guest, which it
# accepts from anywhere. LavinMQ creates this user only when its data
# directory has no users yet, so with a volume a later password change
# needs lavinmqctl change_password, or an empty volume.
set -euo pipefail

if [ -z "${BROKER_ADMIN_PASSWORD:-}" ]; then
  echo "Set BROKER_ADMIN_PASSWORD: the broker won't start with guest:guest" >&2
  exit 1
fi

export LAVINMQ_DEFAULT_USER="${BROKER_ADMIN_USER:-admin}"

# LavinMQ takes the password hashed, RabbitMQ style:
# base64(salt || sha256(salt || password)) with a 4-byte salt
hex_to_bytes() { printf '%b' "$(sed 's/../\\x&/g')"; }
salt=$(head -c4 /dev/urandom | od -An -tx1 | tr -d ' \n')
digest=$( { echo -n "$salt" | hex_to_bytes; printf '%s' "$BROKER_ADMIN_PASSWORD"; } | sha256sum | cut -c1-64)
LAVINMQ_DEFAULT_PASSWORD=$(echo -n "$salt$digest" | hex_to_bytes | base64 -w0)
export LAVINMQ_DEFAULT_PASSWORD

# As the image's own entrypoint: listen on every interface, and let the
# default user connect from outside the container
exec /usr/bin/lavinmq -b 0.0.0.0 --default-user-only-loopback=false "$@"
