FROM alpine:3.22

RUN apk update && apk add --no-cache \
    php82 \
    php82-fpm \
    php82-mysqli \
    php82-phar \
    php82-tokenizer \
    php82-curl \
    php82-mbstring \
    php82-xml \
    php82-openssl \
    php82-zlib \
    php82-zip \
    php82-dom \
    php82-gd \
    php82-pdo_mysql \
    php82-pdo \
    php82-redis \
    php82-ctype \
    curl \
    netcat-openbsd \
    bash

RUN apk add --no-cache mariadb-client

# Symlink php82 -> php so WP-CLI shebang (#!/usr/bin/env php) works
RUN ln -sf /usr/bin/php82 /usr/local/bin/php

# Create www-data user/group so PHP-FPM can run as www-data
RUN addgroup -S www-data 2>/dev/null || true && \
    adduser -S -D -H -G www-data www-data 2>/dev/null || true

RUN curl -O https://wordpress.org/latest.tar.gz && \
    tar -xzf latest.tar.gz && \
    mkdir -p /var/www && \
    mv wordpress /var/www/html && \
    rm latest.tar.gz

# Download WP-CLI to a path outside the volume mount
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

COPY ./www.conf /etc/php82/php-fpm.d/www.conf
COPY ./tools/wp-installer.sh /tools/wp-installer.sh
RUN chmod +x /tools/wp-installer.sh

EXPOSE 9000

CMD ["/tools/wp-installer.sh"]
