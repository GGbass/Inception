# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: gongarci <gongarci@student.42madrid.com    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/01/25 01:45:34 by gongarci          #+#    #+#              #
#    Updated: 2026/02/23 15:12:05 by gongarci         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

all: setup build up

setup:
	mkdir -p /home/gongarci/data/mariadb
	mkdir -p /home/gongarci/data/wordpress
	mkdir -p /home/gongarci/data/portainer

build: 
	docker-compose -f srcs/docker-compose.yml build --no-cache

up:
	docker-compose -f srcs/docker-compose.yml up -d

down:
	docker-compose -f srcs/docker-compose.yml down

clean: down
	docker rmi -f $$(docker images -q)
	docker rm -f $$(docker ps -a -q)

imgs:
	@echo "--- Docker Images ---"
	docker images

rmvols:
	@echo "--- Removing Docker Volumes ---"
	docker volume rm $$(docker volume ls -q)

vols:
	@echo "--- Docker Volumes ---"
	docker volume ls

conts:
	@echo "--- Docker Containers ---"
	docker ps -a

status: imgs conts

re: down all

logs:
	docker-compose -f srcs/docker-compose.yml logs

logs-f: #-f option to follow logs in real time
	docker-compose -f srcs/docker-compose.yml logs -f

git:
	@/bin/bash -c 'read -p "Commit message: " msg; \
	git add . ; \
	if ! git diff --cached --quiet ; then \
		git commit -m "$$msg" ; \
		git push origin main ; \
	else \
		echo "No changes to commit." ; \
	fi'

.PHONY: all setup down git clean re