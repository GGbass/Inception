# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: gongarci <gongarci@student.42madrid.com    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/01/25 01:45:34 by gongarci          #+#    #+#              #
#    Updated: 2026/01/25 01:45:34 by gongarci         ###   ########.fr        #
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

git:
	git add .
	git commit -m "update"
	git push origin main

.PHONY: all down