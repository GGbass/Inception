#!/bin/bash

set -e

USER=${SFTP_USER:-gonzo}
PASSWORD="${SFTP_PASSWORD:-}"
if [ -z "$PASSWORD" ]; then
	echo "FTP/SFTP password not set. Provide SFTP_PASSWORD env." >&2
	exit 1
fi

# Create user if it doesn't exist and set password (Alpine uses adduser, not useradd)
id -u "$USER" > /dev/null 2>&1 || adduser -D -h /var/www/html -s /bin/sh "$USER"

# Set the password for the user
echo "$USER:$PASSWORD" | chpasswd

# Ensure SSH host keys exist
ssh-keygen -A >/dev/null 2>&1 || true

# Ensure the user has ownership of the web directory
mkdir -p /var/run/sshd
mkdir -p /var/www/html

# Keep www-data as owner (for PHP/WordPress to write files)
chown -R www-data:www-data /var/www/html || echo "Warning: Could not change ownership"
chmod -R 775 /var/www/html || echo "Warning: Could not change permissions"

# Add SFTP user to www-data group so they can write
addgroup "$USER" www-data 2>/dev/null || echo "User already in www-data group"

exec /usr/sbin/sshd -D
