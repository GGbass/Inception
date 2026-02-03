#!bin/sh

set -e

cd /var/www/html

if [ ! -f wp-config.php ]; then
	echo "Downloading and configuring WordPress..."
	php wp-cli.phar core download --allow-root
	php wp-cli.phar config create --dbname=wordpress --dbuser=wp_user --
	dbpass=wp_pass --dbhost=mariadb --allow-root
	fi
echo "Installing WordPress..."
php wp-cli.phar core install --url="https://gongarci.42.fr" --title="Inception WordPress" --admin_user="admin" --
admin_user="gongarci" --
admin_password="gonzo1636" --admin_email="admin@gongarci.42.fr" --skip-email --allow-root
echo "WordPress installation completed."
php wp-cli.phar user create wp_user --user_pass=wp_pass --role=administrator