#!/bin/sh

SSL_DIR="/etc/nginx/ssl"

mkdir -p "$SSL_DIR"

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$SSL_DIR/gongarci.key" \
    -out "$SSL_DIR/gongarci.crt" \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/CN=gongarci.42.fr"

# if [ ! -f "$SSL_DIR/gongarci.key" ] || [ ! -f "$SSL_DIR/gongarci.crt" ]; then
#     echo "SSL certificate or key not found!"
#     exit 1
# fi

echo "SSL certificate and key have been created at $SSL_DIR"
