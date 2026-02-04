FROM alpine:3.19

RUN apk update && apk add --no-cache \
    php82 \
    php82-fpm \
    php82-mysqli \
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
    curl \
    bash

RUN curl -O https://wordpress.org/latest.tar.gz && \
    tar -xzf latest.tar.gz && \
    mkdir -p /var/www && \
    mv wordpress /var/www/html && \
    rm latest.tar.gz



RUN apk add --no-cache tini

COPY ./www.conf /etc/php82/php-fpm.d/www.conf

EXPOSE 9000

#ENTRYPOINT ["/sbin/tini", "--"]

CMD ["php-fpm82", "-F"]
