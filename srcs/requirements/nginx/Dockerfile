#current OS from the launcher machine
FROM alpine:3.22

RUN apk update && apk add --no-cache nginx openssl bash

RUN mkdir -p /var/www/static /etc/nginx/ssl

COPY ./tools/make-ssl.sh /tmp/make-ssl.sh

RUN chmod +x /tmp/make-ssl.sh && /tmp/make-ssl.sh && rm /tmp/make-ssl.sh

COPY ./config/default.conf /etc/nginx/http.d/.
COPY ./web/index.html /var/www/static/index.html

EXPOSE 443

#exe NGINX in the first plane PID 1
#daemon off to keep in foreground means not to fork a child process and leave the parent
CMD	["nginx", "-g", "daemon off;"]


##  3 install init  to handle signals cleanly and avoid orphaned processes ??
# this most be up, after installing nginx
#RUN apk add --no-cache tini
#ENTRYPOINT ["/sbin/tini", "--"]
