#!/bin/bash

set -e

mkdir -p /var/lib/mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql /run/mysqld
DB_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-secure_root_pass_2024}"
DB_PASSWORD="${MYSQL_PASSWORD:-secure_pass_2024}"

FIRST_RUN=false
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing database"
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
    FIRST_RUN=true
fi

# Start MariaDB in the background temporarily for setup
mysqld_safe &

# Wait for MariaDB to be ready
echo "Waiting for MariaDB to start..."
while ! mysqladmin ping --silent --skip-ssl 2>/dev/null; do
    sleep 1
done

# Only run initial setup on first run
if [ "$FIRST_RUN" = true ]; then
    echo "Running initial database setup..."
    mysql -u root --skip-ssl <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
DELETE FROM mysql.user WHERE User='';
DROP DATABASE IF EXISTS test;
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF
    echo "Database setup complete"
fi

# Keep MariaDB running in foreground
wait
