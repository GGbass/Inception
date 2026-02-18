# USER Documentation — Inception
*Project by gongarci*

---

## 1. Introduction

This document explains how an end user or administrator can use the Inception project.  
It covers what services are included, how to start and stop the project, how to access the website, where credentials are stored, and how to verify that everything is running correctly.

---

# 2. Services Provided by the Stack

The Inception project deploys the following services:

| Service | Description |
|---------|-------------|
| **NGINX** | Acts as the secure entrypoint to the website using HTTPS (TLSv1.2/1.3). |
| **WordPress + PHP‑FPM** | Hosts the WordPress website and processes PHP requests. |
| **MariaDB** | Stores the WordPress database (users, posts, settings). |

All services run in separate Docker containers and communicate through a private Docker network.

---

# 3. Starting / Stopping the Project annd Accessing the Website

All actions are performed using the `Makefile` located at the root of the project.

### Start the project
```bash
make

This will:
	- Build all Docker images
	- Create the containers
	- Start the entire stack
```

### Stop the project
```bash
make down
This will:
	- Stop all running containers
	- Remove the containers (but not the images or volumes)
```

### Stop and clean
```bash
make clean
This will:
	- Stop and remove all containers
	- Remove all images
```
### list volumes
```bash
make vols
This will:
	- List all Docker volumes on the system, including those used by this project.
```	
### remove volumes
```bash
make rmvols
This will:
	- Remove all Docker volumes on the system, including those used by this project. Use with caution, as this will delete all data stored in those volumes.
```
### Follow logs
```bash
make logs
This will:
	- Follow the logs of all containers defined in the `docker-compose.yml` file, allowing you to see real-time output from each service.
```
### List images and containers
```bash
make imgs && make conts
This will:
	- `make imgs`: List all Docker images on the system, including those built for this project.
	- `make conts`: List all Docker containers on the system, including those running for this project.
```
### Check status
```bash
make status
This will:
	- Provide a quick overview of the current state of the Docker environment, showing both the images available and the containers running or stopped.
```
### Clean up all resources
```bash
make clean
This will:
	- Stop and remove all containers defined in the `docker-compose.yml` file, and then remove all Docker volumes on the system, effectively cleaning up all resources used by the project.
```

### Check website availability

```bash
curl -I https://gongarci.42.fr
https://gongarci.42.fr #in webside
this will:
	- Check if the website is accessible and responding correctly.
```

### Check database connection

```bash
docker exec -it wordpress_db mysql bash && ping -h mariadb -u root -p
This will:
	- Access the MariaDB container and attempt to connect to the database using the root credentials, verifying that the database service is running and accepting connections.
```

### Check WordPress admin panel

```bash
https://gongarci.42.fr/wp-admin
This will:
	- Access the WordPress admin panel, allowing you to log in with the admin credentials and manage the website content and settings.
	- Check the correct id should be in the credentials.txt file
	- Check that the admin panel is accessible and functioning properly.
```

