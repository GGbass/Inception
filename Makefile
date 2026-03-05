# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: gongarci <gongarci@student.42madrid.com    +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/01/25 01:45:34 by gongarci          #+#    #+#              #
#    Updated: 2026/03/04 21:00:53 by gongarci         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

COMPOSE			= docker compose -f srcs/docker-compose.yml
COMPOSE_BONUS	= docker compose -f srcs/docker-compose.yml -f srcs/docker-compose.bonus.yml

all: setup build up

bonus: setup setup-bonus build-bonus up-bonus

setup:
	mkdir -p /home/gongarci/data/mariadb
	mkdir -p /home/gongarci/data/wordpress

setup-bonus:
	mkdir -p /home/gongarci/data/portainer

build: 
	$(COMPOSE) build --no-cache

build-bonus:
	$(COMPOSE_BONUS) build --no-cache

up:
	$(COMPOSE) up -d

up-bonus:
	$(COMPOSE_BONUS) up -d

down:
	$(COMPOSE) down

downbonus:
	$(COMPOSE_BONUS) down

delnet:
	docker network rm $$(docker network ls -q)
#@docker network ls --filter type=custom -q | xargs -r docker network rm
# to delete all networks even those mandatory needed for docker to work


clean:
	$(COMPOSE) down --rmi all --volume --remove-orphans

cleanbonus:
	$(COMPOSE_BONUS) down --rmi all --volumes --remove-orphans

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

rebonus: downbonus bonus

logs:
	$(COMPOSE) logs

logs-f:
	$(COMPOSE) logs -f

logs-bonus:
	$(COMPOSE_BONUS) logs -f

ports: ## Show what process is holding each relevant port on the host
	@echo "--- Ports in use (443, 80, 3306, 9000, 6379, 8080) ---"
	@sudo ss -tlnp | grep -E ':443|:80|:3306|:9000|:6379|:8080' || echo "none found"

zombie: ## Check for non-Docker processes squatting on your ports
	@echo "--- Docker mapped ports ---"
	@docker ps --format "table {{.Names}}\t{{.Ports}}"
	@echo ""
	@echo "--- Host OS listening ports ---"
#@sudo ss -tlnp | grep -E ':443|:80|:3306|:9000|:6379|:8080' || echo "none found"

del_database:
	rm -rf /home/gongarci/data/mariadb/*
	rm -rf /home/gongarci/data/wordpress/*
	rm -rf /home/gongarci/data/portainer/*

git:
	@/bin/bash -c 'read -p "Commit message: " msg; \
	git add . ; \
	if ! git diff --cached --quiet ; then \
		git commit -m "$$msg" ; \
		git push origin main ; \
	else \
		echo "No changes to commit." ; \
	fi'

.PHONY: all bonus setup setup-bonus build build-bonus up up-bonus down downbonus \
        clean re rebonus logs logs-f logs-bonus git ports zombie delnet \
        imgs rmvols vols conts status del_database 