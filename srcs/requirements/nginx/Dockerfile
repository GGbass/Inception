#current OS from the launcher machine
#FROM ubuntu
FROM alpine:3.19

#instalation

RUN apk update
#-y to avoid prompt during the installation
RUN apk add nginx openssl --no-cache

EXPOSE	443

#exe NGINX in the first plane PID 1
CMD	["nginx", "-g", "daemon off;"]