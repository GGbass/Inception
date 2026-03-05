#!/bin/sh
set -e

# Wait for MariaDB to be ready
wait_for_db() {
  echo "Waiting for database at mariadb:3306..."
  tries=0
  while ! mysqladmin ping -h mariadb --silent --skip-ssl >/dev/null 2>&1; do
    tries=$((tries+1))
    if [ "$tries" -ge 60 ]; then
      echo "Database did not become ready in time" >&2
      exit 1
    fi
    sleep 3
  done
  echo "Database is ready."
}

cd /var/www/html

# Database variables from .env
DB_NAME="${MYSQL_DATABASE:-wordpress}"
DB_USER="${MYSQL_USER:-wp_user}"
DB_PASSWORD="${MYSQL_PASSWORD:-wp_pass}"
DB_HOST="mariadb"

# WordPress admin variables
WP_ADMIN_USER="${WORDPRESS_ADMIN_USER:-goncarci42}"
WP_ADMIN_PASSWORD="${WP_ADMIN_PASSWORD:-Gonzalo1636@}"
DOMAIN_NAME="${DOMAIN_NAME:-gongarci.42.fr}"

WP_CLI="/usr/local/bin/wp"

# Wait for DB
wait_for_db

# If Redis is not reachable, disable object cache BEFORE any WP-CLI command
# that loads WordPress (object-cache.php drop-in would crash the boot)
if ! nc -z redis 6379 >/dev/null 2>&1; then
  echo "Redis not available — disabling object cache"
  rm -f /var/www/html/wp-content/object-cache.php
  if [ -f wp-config.php ]; then
    $WP_CLI config set WP_CACHE false --type=constant --raw --allow-root 2>/dev/null || true
  fi
fi

# Download WordPress if not present
if [ ! -f wp-includes/version.php ]; then
  echo "Downloading WordPress core..."
  $WP_CLI core download --allow-root
else
  echo "WordPress core already present"
fi

# Create wp-config.php if missing
if [ ! -f wp-config.php ]; then
  echo "Creating wp-config.php..."
  $WP_CLI config create \
    --dbname="$DB_NAME" \
    --dbuser="$DB_USER" \
    --dbpass="$DB_PASSWORD" \
    --dbhost="$DB_HOST" \
    --skip-check \
    --allow-root
fi

# Install WordPress if not already installed
if ! $WP_CLI core is-installed --allow-root >/dev/null 2>&1; then
  echo "Installing WordPress..."
  $WP_CLI core install \
    --url="https://$DOMAIN_NAME" \
    --title="Inception" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="admin@$DOMAIN_NAME" \
    --skip-email \
    --allow-root
  echo "WordPress installed. Admin user: $WP_ADMIN_USER"
fi

# Set proper permissions for WordPress directories
echo "Setting directory permissions..."
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;
chmod 755 /var/www/html
chmod 755 /var/www/html/wp-content
chmod 755 /var/www/html/wp-content/plugins
chmod 755 /var/www/html/wp-content/themes
chmod 755 /var/www/html/wp-content/uploads

# Remove any existing invalid object-cache.php drop-in
if [ -f /var/www/html/wp-content/object-cache.php ]; then
  echo "Removing existing object-cache.php..."
  rm -f /var/www/html/wp-content/object-cache.php
fi

# Install Redis Cache plugin
echo "Installing Redis Cache plugin..."
$WP_CLI plugin install redis-cache --allow-root 2>/dev/null || true

# Configure Redis constants in wp-config.php BEFORE activating
echo "Configuring Redis constants..."
$WP_CLI config set WP_REDIS_HOST "redis" --type=constant --allow-root 2>/dev/null || true
$WP_CLI config set WP_REDIS_PORT 6379 --type=constant --raw --allow-root 2>/dev/null || true
$WP_CLI config set WP_CACHE true --type=constant --raw --allow-root 2>/dev/null || true
$WP_CLI config set WP_CACHE_KEY_SALT "$DOMAIN_NAME" --type=constant --allow-root 2>/dev/null || true

# Activate the Redis Cache plugin
echo "Activating Redis Cache plugin..."
$WP_CLI plugin activate redis-cache --allow-root 2>/dev/null || true

# Enable the drop-in using WP-CLI
echo "Enabling Redis object cache..."
$WP_CLI redis enable --allow-root 2>/dev/null || true

# Allow direct filesystem access (WordPress will use this when SFTP not available)
echo "Configuring direct filesystem access..."
$WP_CLI config set FS_METHOD "direct" --type=constant --allow-root 2>/dev/null || true

echo "Setting final ownership to www-data..."
chown -R www-data:www-data /var/www/html
echo "Setup complete"
echo "Starting PHP-FPM..."
exec php-fpm82 -F
