#!/bin/bash
set -euo pipefail

MASTER_IP=${MASTER_IP:-"192.168.56.10"}
JOIN_FILE="/vagrant/join-command.sh"

# Wait for master to write the join command
echo ">>> [worker] Waiting for master to write join command ..."
RETRIES=60
for i in $(seq 1 $RETRIES); do
  if [ -f "${JOIN_FILE}" ]; then
    echo "  Join file found after ${i} attempts."
    break
  fi
  if [ "$i" -eq "$RETRIES" ]; then
    echo "ERROR: join-command.sh not found after ${RETRIES} retries. Aborting."
    exit 1
  fi
  sleep 5
done

echo ">>> [worker] Joining the cluster"
bash "${JOIN_FILE}"
 
echo ">>> [worker] $(hostname) joined the cluster successfully."