#!/usr/bin/env bash
set -euo pipefail

# Simple WireGuard setup script.
# Edit these values if you want to use a different config name or location.
CONFIG_SOURCE="./wireguard.conf"
INTERFACE_NAME="wg0"
CONFIG_DEST="/etc/wireguard/${INTERFACE_NAME}.conf"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run this script with sudo:"
  echo "  sudo $0"
  exit 1
fi

if [[ ! -f "${CONFIG_SOURCE}" ]]; then
  echo "Could not find ${CONFIG_SOURCE}."
  echo "Run this script from the directory containing wireguard.conf."
  exit 1
fi

echo "Installing WireGuard..."
apt update
apt install -y wireguard

echo "Installing WireGuard config to ${CONFIG_DEST}..."
install -d -m 0700 /etc/wireguard
install -m 0600 "${CONFIG_SOURCE}" "${CONFIG_DEST}"

echo "Enabling WireGuard service wg-quick@${INTERFACE_NAME}..."
systemctl enable "wg-quick@${INTERFACE_NAME}"

echo "Starting WireGuard..."
if systemctl restart "wg-quick@${INTERFACE_NAME}"; then
  echo "Done. WireGuard is installed and running as ${INTERFACE_NAME}."
  echo "Check status with:"
  echo "  sudo systemctl status wg-quick@${INTERFACE_NAME}"
  echo "  sudo wg show"
else
  echo "Failed to start WireGuard. Check the service logs with:"
  echo "  sudo journalctl -u wg-quick@${INTERFACE_NAME} --no-pager"
  exit 1
fi
