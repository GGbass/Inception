#current OS from the launcher machine
FROM alpine:3.19

#instalation

RUN apk update && apk add nginx openssl --no-cache
#-y to avoid prompt during the installation


EXPOSE	443

#exe NGINX in the first plane PID 1
CMD	["nginx", "-g", "daemon off;"]

## is missing to copy the setting otherwise  TLS won't work, 

#COPY conf/nginx.conf    /etc/nginx/nginx.conf
#COPY conf/site.conf    /etc/nginx/conf.d

## missing TLS certificates and key material like action:

## install init  to handle signals cleanly and avoid orphaned processes ??
#RUN apk add --no-cache tini
#ENTRYPOINT ["/sbin/tini", "--"]
