#current OS from the launcher machine
FROM alpine:3.19

#instalation

RUN apk update && apk add --no-cache nginx openssl bash

RUN mkdir -p /var/www/static /etc/nginx/ssl

COPY ./utils/make-ssl.sh /tmp/make-ssl.sh

RUN chmod +x /tmp/make-ssl.sh && /tmp/make-ssl.sh && rm /tmp/make-ssl.sh

# Generate self-signed SSL certificate
# RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
#     -keyout /etc/nginx/ssl/gongarci.key \
#     -out /etc/nginx/ssl/gongarci.crt \
#     -subj "/C=FR/ST=IDF/L=Paris/O=42/CN=gongarci.42.fr"

COPY ./config/default.conf /etc/nginx/http.d/.
COPY ./web/index.html /var/www/html/index.html
COPY ./web/index.php /var/www/html/index.php

EXPOSE 443

#exe NGINX in the first plane PID 1
#daemon off to keep in foreground means not to fork a child process and leave the parent
CMD	["nginx", "-g", "daemon off;"]

## 1 is missing to copy the setting otherwise  TLS won't work, 

#COPY conf/nginx.conf    /etc/nginx/nginx.conf
#COPY conf/site.conf    /etc/nginx/conf.d

## 2  missing TLS certificates and key material like action:

##  3 install init  to handle signals cleanly and avoid orphaned processes ??
# this most be up, after installing nginx
#RUN apk add --no-cache tini
#ENTRYPOINT ["/sbin/tini", "--"]
