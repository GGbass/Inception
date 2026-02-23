#!/bin/sh
set -e

# Wait for MariaDB to be ready (uses mysqladmin from php container or mysql-client)
wait_for_db() {
  echo "Waiting for database at ${WORDPRESS_DB_HOST:-mariadb:3306}..."
  tries=0
  while ! mysqladmin ping -h "${DB_HOST_ONLY:-mariadb}" --silent >/dev/null 2>&1; do
    tries=$((tries+1))
    if [ "$tries" -ge 30 ]; then
      echo "Database did not become ready in time" >&2
      exit 1
    fi
    sleep 2
  done
  echo "Database is ready."
}

# Read secrets (use /run/secrets if available, fallback to env)
read_secret() {
  file="$1"
  fallback="$2"
  if [ -f "$file" ]; then
    tr -d '\r\n' < "$file"
  else
    printf '%s' "$fallback"
  fi
}

# Set variables (do not hardcode passwords here)
DB_NAME="${MYSQL_DATABASE:-wordpress}"
DB_USER="${WORDPRESS_DB_USER:-wp_user}"
DB_HOST_ONLY="${WORDPRESS_DB_HOST%%:*:-mariadb}"
DB_HOST="${WORDPRESS_DB_HOST:-mariadb:3306}"

WP_DB_PASSWORD="$(read_secret /run/secrets/wp_db_password "${WP_DB_PASSWORD:-${MYSQL_PASSWORD:-}}")"
ROOT_DB_PASSWORD="$(read_secret /run/secrets/db_root_password "${MYSQL_ROOT_PASSWORD:-}")"
WP_ADMIN_USER="${WORDPRESS_ADMIN_USER:-gongarci42}"
WP_ADMIN_PASSWORD="$(read_secret /run/secrets/wp_admin_password "${WP_ADMIN_PASSWORD:-}")"


cd /var/www/html

# WP-CLI installed at /usr/local/bin/wp
WP_CLI="/usr/local/bin/wp"

# Wait for DB
wait_for_db

# Ensure WordPress core files exist before configuring
if [ ! -f wp-includes/version.php ]; then
  echo "Downloading WordPress core..."
  php "$WP_CLI" core download --allow-root
else
  echo "WordPress core already present. Skipping download."
fi

# Create wp-config.php if missing, using secrets and env vars
if [ ! -f wp-config.php ]; then
  echo "Generating wp-config.php..."
  php "$WP_CLI" config create \
    --dbname="$DB_NAME" \
    --dbuser="$DB_USER" \
    --dbpass="$WP_DB_PASSWORD" \
    --dbhost="$DB_HOST" \
    --skip-check \
    --allow-root
fi

# Ensure DB credentials inside wp-config.php always match env/secrets
if [ -f wp-config.php ]; then
  php "$WP_CLI" config set DB_NAME "$DB_NAME" --type=constant --allow-root
  php "$WP_CLI" config set DB_USER "$DB_USER" --type=constant --allow-root
  php "$WP_CLI" config set DB_PASSWORD "$WP_DB_PASSWORD" --type=constant --allow-root
  php "$WP_CLI" config set DB_HOST "$DB_HOST" --type=constant --allow-root
fi

# If WordPress not installed, install it (use a non-admin DB username for the WP admin account)
if ! php "$WP_CLI" core is-installed --allow-root >/dev/null 2>&1; then
  echo "Installing WordPress..."
  # Use a site admin username that does NOT contain 'admin' per project rules
  ADMIN_USER="${WP_ADMIN_USER:-siteowner42}"
  ADMIN_PASS="${WP_ADMIN_PASSWORD:-$(openssl rand -base64 16)}"
  php "$WP_CLI" core install \
    --url="${DOMAIN_NAME:-https://yourlogin.42.fr}" \
    --title="Inception WordPress" \
    --admin_user="$ADMIN_USER" \
    --admin_password="$ADMIN_PASS" \
    --admin_email="${WP_ADMIN_EMAIL:-admin@${DOMAIN_NAME:-example.com}}" \
    --skip-email \
    --allow-root
  echo "WP admin created: $ADMIN_USER"
fi

# Configure Redis cache
if php "$WP_CLI" plugin is-installed redis-cache --allow-root 2>/dev/null; then
  echo "Redis Cache plugin already installed"
else
  echo "Installing Redis Cache plugin..."
  php "$WP_CLI" plugin install redis-cache --activate --allow-root
fi

# Set Redis configuration in wp-config.php
php "$WP_CLI" config set WP_REDIS_HOST "${WP_REDIS_HOST:-redis}" --type=constant --allow-root
php "$WP_CLI" config set WP_REDIS_PORT "${WP_REDIS_PORT:-6379}" --type=constant --raw --allow-root
php "$WP_CLI" config set WP_CACHE true --type=constant --raw --allow-root

# Create application WP user (this is a WordPress user, not a DB user)
if ! php "$WP_CLI" user get wp_user --allow-root >/dev/null 2>&1; then
  php "$WP_CLI" user create wp_user "${WP_USER_EMAIL:-wp_user@${DOMAIN_NAME:-example.com}}" \
    --user_pass="$WP_DB_PASSWORD" --role=administrator --allow-root
fi

# Finally exec php-fpm as PID 1 (adjust binary name to your image)
exec php-fpm82 -F
