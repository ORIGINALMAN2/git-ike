#!/usr/bin/env bash
# Run a RouterOS command on a MikroTik over SSH, using key authentication only.
#
#   MIKROTIK_HOST=192.168.88.1 ./mikrotik.sh                 # show system status
#   MIKROTIK_HOST=192.168.88.1 ./mikrotik.sh '/ip address print'
#
# Optional: MIKROTIK_USER (claude), MIKROTIK_PORT (22),
#           MIKROTIK_KEY (~/.ssh/mikrotik), MIKROTIK_PROXY (an ssh ProxyCommand)
set -euo pipefail

host=${MIKROTIK_HOST:?set MIKROTIK_HOST to the router address}
user=${MIKROTIK_USER:-claude}
port=${MIKROTIK_PORT:-22}
key=${MIKROTIK_KEY:-$HOME/.ssh/mikrotik}

[ -r "$key" ] || { echo "SSH private key not found: $key" >&2; exit 1; }

# accept-new: trust the host key on first connection, refuse if it later changes.
opts=(-i "$key" -p "$port"
  -o IdentitiesOnly=yes -o BatchMode=yes
  -o PreferredAuthentications=publickey
  -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10)
[ -z "${MIKROTIK_PROXY:-}" ] || opts+=(-o "ProxyCommand=$MIKROTIK_PROXY")

[ $# -gt 0 ] || set -- '/system identity print; /system resource print'
exec ssh "${opts[@]}" "$user@$host" "$*"
