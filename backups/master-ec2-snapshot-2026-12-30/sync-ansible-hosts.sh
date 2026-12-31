#!/bin/bash
set -euo pipefail
export KUBECONFIG=/etc/kubernetes/admin.conf

INVENTORY_FILE="/root/inventory/hosts"
TMP_FILE="/tmp/ansible_hosts.tmp"

mkdir -p "$(dirname "$INVENTORY_FILE")"

# Extracting the Internal IPs of ONLY Ready Worker nodes, excluding Control-plane.
WORKER_IPS=$(kubectl get nodes --selector='!node-role.kubernetes.io/control-plane' \
  -o jsonpath='{range .items[*]}{.status.conditions[?(@.type=="Ready")].status}{"\t"}{.status.addresses[?(@.type=="InternalIP")].address}{"\n"}{end}' \
  | awk '$1 == "True" {print $2}' | sort -u)

{
  echo "[workers]"
  for ip in $WORKER_IPS; do
    if [ -n "$ip" ]; then
      echo "$ip ansible_user=ec2-user ansible_ssh_private_key_file=/root/.ssh/id_rsa"
    fi
  done
} > "$TMP_FILE"

mv "$TMP_FILE" "$INVENTORY_FILE"
