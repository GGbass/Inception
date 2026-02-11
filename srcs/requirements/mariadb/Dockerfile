FROM alpine:3.19

RUN apk update && apk add --no-cache mariadb mariadb-client bash

RUN mkdir -p /run/mysqld && \
    mkdir -p /var/lib/mysql && \
    chown -R mysql:mysql /var/lib/mysql

COPY mariadb-server.cnf /etc/my.cnf.d/.
COPY tools/sql-setup.sh /usr/local/bin/sql-setup.sh
RUN chmod +x /usr/local/bin/sql-setup.sh

EXPOSE 3306

CMD ["/usr/local/bin/sql-setup.sh"]

