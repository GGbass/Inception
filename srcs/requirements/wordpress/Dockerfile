FROM alpine:3.19

RUN apk update && apk add --no-cache \
    php8-fpm \
    php8-mysqli \
    php8-json \
    php8-curl \
    php8-mbstring \
    php8-xml \
    php8-phar \
    php8-openssl \
    php8-zlib \
    php8-zip \
    php8-dom \
    php8-gd \
    php8-iconv \
    php8-session \
    php8-ctype \
    php8-fileinfo \
    php8-tokenizer \
    php8-pdo_mysql \
    php8-pdo \
    curl \
    bash

RUN apk add --no.cache tini

ENTRYPOINT ["/sbin/tini", "--"]

EXPOSE 9000

CMD ["php-fpm8", "-F"]
