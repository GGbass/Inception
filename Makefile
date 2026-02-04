# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: gongarci <gongarci@student.42madrid.com    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/01/25 01:45:34 by gongarci          #+#    #+#              #
#    Updated: 2026/02/03 12:57:00 by gongarci         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

all:
	docker compose -f srcs/docker-compose.yml build --no-cache
	docker compose -f srcs/docker-compose.yml up -d

down:
	docker compose -f srcs/docker-compose.yml down



clean: down
	docker rmi -f $$(docker images -q)
	docker rm -f $$(docker ps -a -q)

imgs:
	@echo "--- Docker Images ---"
	docker images

conts:
	@echo "--- Docker Containers ---"
	docker ps -a

status: imgs conts

logs:
	docker compose -f srcs/docker-compose.yml logs

logs-f:
	docker compose -f srcs/docker-compose.yml logs -f

git:
	@/bin/bash -c 'read -p "Commit message: " msg; \
	git add . ; \
	if ! git diff --cached --quiet ; then \
		git commit -m "$$msg" ; \
		git push origin main ; \
	else \
		echo "No changes to commit." ; \
	fi'

.PHONY: all down git clean