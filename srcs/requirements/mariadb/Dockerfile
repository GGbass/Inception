FROM alpine:3.19


RUN apk update && apk add --no-cache mariadb mariadb-client bash

RUN mkdir -p /run/mysqld && \
    mkdir -p /var/lib/mysql && \
    chown -R mysql:mysql /var/lib/mysql

    
EXPOSE 3306


CMD ["mysqld_safe"]


#
#
#
#
#
#
#
#
#
#
#
#
#
