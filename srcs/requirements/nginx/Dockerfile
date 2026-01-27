#current OS from the launcher machine
FROM alpine:3.19

#instalation

RUN apk update && apk add --no-cache nginx openssl

RUN mkdir -p /var/www/static

COPY ./web/index.html /var/www/html/index.html
COPY ./config/default.conf /etc/nginx/http.d/.
COPY ./web/index.php /var/www/html/index.php

EXPOSE 443
#test purpose
EXPOSE 80 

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
