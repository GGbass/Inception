DEFAULT = \033[0;39m
GRAY = \033[0;90m
RED = \033[0;91m
GREEN = \033[0;92m
YELLOW = \033[0;93m
BLUE = \033[0;94m
MAGENTA = \033[0;95m
CYAN = \033[0;96m
WHITE = \033[0;97m

all:
###	#echo $(GREEN) "Building all targets..." $(DEFAULT)
	docker compose -f srcs/docker-compose.yml build --no-cache
	docker compose -f srcs/docker-compose.yml up -d
down:
###	echo $(YELLOW) "Stopping all services..." $(DEFAULT)
	docker compose -f srcs/docker-compose.yml down

.PHONY: all down