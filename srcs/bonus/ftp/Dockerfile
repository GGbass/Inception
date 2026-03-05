FROM alpine:3.22

RUN apk update && apk add --no-cache \
	openssh-server \
	bash \
	shadow && \
	rm -rf /var/cache/apk/*

# Create www-data user (group might already exist in Alpine)
RUN adduser -D -S -h /var/www -s /sbin/nologin www-data 2>/dev/null || true

RUN mkdir -p /var/run/sshd /var/www/html

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22

CMD ["/entrypoint.sh"]
