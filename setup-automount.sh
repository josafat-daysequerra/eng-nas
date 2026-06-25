#!/usr/bin/env bash
set -euo pipefail

# Simple Samba/CIFS automount setup.
# Edit these values if your share, mount location, or credentials file changes.
SHARE="//10.1.10.201/Engineering"
MOUNT_POINT="/media/Engineering"
CREDS_FILE="/etc/samba/creds"
FSTAB_OPTIONS="credentials=${CREDS_FILE},uid=1000,gid=1000,_netdev,x-systemd.automount,x-systemd.requires=network-online.target"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run this script with sudo:"
  echo "  sudo $0"
  exit 1
fi

read -r -p "Samba username: " SMB_USERNAME
read -r -s -p "Samba password: " SMB_PASSWORD
echo

if [[ -z "${SMB_USERNAME}" || -z "${SMB_PASSWORD}" ]]; then
  echo "Username and password cannot be empty."
  exit 1
fi

echo "Installing required packages..."
apt update
apt install -y samba samba-common-bin smbclient cifs-utils

echo "Writing credentials to ${CREDS_FILE}..."
install -d -m 0755 "$(dirname "${CREDS_FILE}")"
cat > "${CREDS_FILE}" <<EOF
username=${SMB_USERNAME}
password=${SMB_PASSWORD}
EOF
chmod 600 "${CREDS_FILE}"

echo "Creating mount point ${MOUNT_POINT}..."
mkdir -p "${MOUNT_POINT}"

FSTAB_LINE="${SHARE} ${MOUNT_POINT} cifs ${FSTAB_OPTIONS} 0 0"
FSTAB_BACKUP="/etc/fstab.backup.$(date +%Y%m%d-%H%M%S)"

echo "Backing up /etc/fstab to ${FSTAB_BACKUP}..."
cp /etc/fstab "${FSTAB_BACKUP}"

# Remove any existing entry for this share or mount point, then add the current one.
echo "Updating /etc/fstab..."
awk -v share="${SHARE}" -v mount_point="${MOUNT_POINT}" '
  $1 == share || $2 == mount_point { next }
  { print }
' /etc/fstab > /tmp/fstab.samba-automount
printf '%s\n' "${FSTAB_LINE}" >> /tmp/fstab.samba-automount
cat /tmp/fstab.samba-automount > /etc/fstab
rm /tmp/fstab.samba-automount

echo "Testing mount configuration..."
if mount -a; then
  echo "Done. Samba share is configured to automount:"
  echo "  ${SHARE} -> ${MOUNT_POINT}"
else
  echo "mount -a failed. Restoring previous /etc/fstab from ${FSTAB_BACKUP}..."
  cp "${FSTAB_BACKUP}" /etc/fstab
  echo "Restored /etc/fstab. Please check the share path, credentials, and network access."
  exit 1
fi
