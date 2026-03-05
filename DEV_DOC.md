

# DEV_DOC.md  


## Developer Documentation — Inception  


### (Project by gongarci from 42 Madrid)

---

## 📌 Overview

This document explains how to set up, build, and manage the Inception project from a developer’s perspective.  
It covers the environment configuration, project structure, Docker architecture, and the commands required to run and maintain the stack.

According to the subject:

> “Set up the environment from scratch (prerequisites, configuration files, secrets).”  
> “Build and launch the project using the Makefile and Docker Compose.”  
> “Use relevant commands to manage the containers and volumes.”  
> “Identify where the project data is stored and how it persists.”

This document fulfills those requirements.

---

# 1. 🧱 Project Structure

Your repository should follow this structure:

.
├── Makefile
├── .env
├── secrets/
│   ├── db_password.txt
│   ├── db_root_password.txt
│   └── credentials.txt
└── srcs/
├── docker-compose.yml
└── requirements/
├── nginx/
├── wordpress/
├── mariadb/
├── bonus/ (optional)
└── tools/


### Purpose of each directory

| Path | Description |
|------|-------------|
| `Makefile` | Automates build, start, stop, and clean operations. |
| `.env` | Stores environment variables (non‑sensitive). |
| `secrets/` | Stores passwords and credentials (ignored by Git). |
| `srcs/docker-compose.yml` | Defines all services, volumes, and networks. |
| `srcs/requirements/*` | Contains Dockerfiles and configs for each service. |
| `/home/gongarci/data` | Host directory where Docker volumes persist. |

---

# 2. 🛠️ Setting Up the Environment From Scratch

Follow these steps when cloning the project on a new machine.

## 2.1 Install required software

Inside your virtual machine:

```bash
sudo apt update
sudo apt install docker.io docker-compose make
```

## 2.2 Create persistent volume directories
mkdir -p /home/gongarci/data/db
mkdir -p /home/gongarci/data/wp


## 2.3 Add secrets && .env variables

- Create the `secrets/` directory and add the following files with appropriate content:
  - `db_password.txt`: contains the password for the database user
  - `db_root_password.txt`: contains the root password for the database
  - `credentials.txt`: contains the username and database name for WordPress (format: username:database_name)

- Configure your `.env` file with the following variables:
```env
DOMAIN_NAME=gongarci.42.fr
MYSQL_USER=your_db_user
MYSQL_DATABASE=your_db_name
MYSQL_PASSWORD=your_wp_db_password
MYSQL_ROOT_PASSWORD=your_root_password
WP_ADMIN_PASSWORD=your_admin_password
```
Warning: Do not commit the `secrets/` directory or the `.env` file to version control, as they contain sensitive information, otherwise the note will be 0.

3. 🚀 Building and Launching the Project

#### make

This will run the following commands:
- `docker compose -f srcs/docker-compose.yml build --no-cache`
- `docker compose -f srcs/docker-compose.yml up -d`

and do the following:
- Build the Docker images for NGINX, WordPress, and MariaDB using the Dockerfiles in `srcs/requirements/`.
- Create and start the containers for each service.

#### make down

This will run the following command:
- `docker compose -f srcs/docker-compose.yml down`
and do the following:
- Stop and remove all containers defined in the `docker-compose.yml` file.
- Remove the default network created by Docker Compose for this project.
- Note: The volumes will not be removed, so your data will persist.

#### make vols

This will run the following command:
- `docker volume ls`
and do the following:
- List all Docker volumes on the system, including those used by this project.

#### make rmvols

This will run the following command:
- `docker volume rm $(docker volume ls -q)`
and do the following:
- Remove all Docker volumes on the system, including those used by this project. Use with caution, as this will delete all data stored in those volumes.

#### make logs

This will run the following command:
- `docker compose -f srcs/docker-compose.yml logs -f`
and do the following:
- Follow the logs of all containers defined in the `docker-compose.yml` file, allowing you to see real-time output from each service.

#### make imgs && make conts

These will run the following commands:
- `docker images`
- `docker ps -a`
and do the following:
- `make imgs`: List all Docker images on the system, including those built for this project.
- `make conts`: List all Docker containers on the system, including those running for this project.

#### make status

This will run the following commands:
- `run make imgs and make conts`

and do the following:
- Provide a quick overview of the current state of the Docker environment, showing both the images available and the containers running or stopped.

#### make clean

This will run the following commands:
- `docker compose -f srcs/docker-compose.yml down`
- `docker volume rm $(docker volume ls -q)`

and do the following:
- Stop and remove all containers defined in the `docker-compose.yml` file, and then remove all Docker volumes on the system, effectively cleaning up all resources used by the project.

#### logs and make logs

to follow the logs of a specific container, you can use:
- `docker logs -f nginx`
- `docker logs -f wordpress`
- `docker logs -f mariadb`
- `make logs` to follow the logs of all containers at once.

#### Restart a service without stopping the entire stack:
- `docker compose -f srcs/docker-compose.yml restart nginx`
- `docker compose -f srcs/docker-compose.yml restart wordpress`
- `docker compose -f srcs/docker-compose.yml restart mariadb`

### 5. 💾 Data Persistence

The subject specifies:

“Your volumes will be available in the /home/login/data folder of the host machine.”

Your persistent data lives here:
- Database data: `/home/gongarci/data/db`
- WordPress files: `/home/gongarci/data/wp`

### 6. 🌐 Network

The project uses a custom Docker bridge network.

The subject states:

“Using network: host… is forbidden.”

Your docker-compose.yml defines a network such as:
networks:
  inception:
    driver: bridge 


### 7. 🧩 Summary of the Stack
- **1. NGINX web server**
- **2. WordPress instance running with php‑fpm**
- **3. MariaDB database**
- **4. Two persistent volumes (database + WordPress files)**
- **5. Dedicated Docker network**
- **6. Makefile that builds and orchestrates everything**


#### ADMINER (optional bonus)

What is Adminer's functionality?

Adminer is a lightweight database management tool (similar to phpMyAdmin). It allows you to:

1. Browse database tables - View all tables in your WordPress database
2. Execute SQL queries - Run custom SQL commands directly
3. Manage data - Insert, update, delete records in your database tables
4. View structure - See table schemas, indexes, foreign keys
5. Import/Export - Backup or restore your database
6. User management - Create/modify database users and permissions
7. Debug WordPress - Check what's stored in the database (posts, users, options, etc.)

It's particularly useful for debugging WordPress issues, viewing what data is stored, or performing database maintenance tasks without needing command-line access to MySQL.



##### Adminer Login Credentials

Access Adminer at: http://login.42.fr:8080  **or the port you've mapped in your docker-compose.yml**

- Use these credentials to connect to your MariaDB database:
```
•  System: MySQL (or leave as default)
•  Server: mariadb (the container name)
•  Username: wp_user 
•  Password: secure_wp_pass_2024
•  Database: wordpress
```

```
Or to connect as root:
•  Username: root
•  Password: secure_root_pass_2024
•  Database: (leave empty or select wordpress)
```
#### Redis Cache

What is Redis Cache?
Redis is an in-memory data structure store that can be used as a caching layer for WordPress. It helps improve performance by storing frequently accessed data (like database query results) in memory, reducing the load on the database and speeding up page load times.

##### How check redis is working?
```
- 1.- docker ps -a  **container is up and running**

- 2.- Test Redis connection from WordPress container:
  - docker exec wordpress redis-cli -h redis -p 6379 ping // should return PONG

- 3.- Check Redis keys (wordpress should create cache entries):
  - docker exec redis redis-cli KEYS '*' // should show keys like "wp_cache:..." if caching is working
- 4.- Monitor Redis in real-time
  - docker exec redis redis-cli MONITOR // should show commands being executed as WordPress interacts with Redis

- 5.- Wordpress Admin Dashboard
  - Navigate to your WordPress admin panel at https://gongarci.42.fr/wp-admin and look for the Redis Cache plugin in the plugins section. It should show connection status.
```