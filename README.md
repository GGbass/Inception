### This project has been created as part of the 42 curriculum by gongarci


# Inception


## Description

Inception is a project that focuses on containerization and orchestration using Docker. The goal of this project is to create a web application that can be deployed and managed using these technologies. The project involves building a web application, containerizing it using Docker, and then orchestrating the deployment.


### The project consists of deploying:

> - **1. NGINX server with TLSv1.2 or TLSv1.3**
> - **2. WordPress instance running with php‑fpm**
> - **3. MariaDB database**
> - **4. Two persistent volumes (database + WordPress files)**
> - **5. dedicated Docker network**
> - **6. Makefile that builds and orchestrates everything**


### Instructions and requirements


#### **Prerequisites:**
> - A Linux virtual machine
> - Docker & Docker Compose installed
> - A domain name pointing to your local IP: (gongarci.42.fr) my case.

> #### **How to run the project:**

> - **1. Create the required directory structure and volumes on your host machine**
> 	- mkdir -p /home/gongarci/data/db  # /home/42longin/data/db
> 	- mkdir -p /home/gongarci/data/wp  # /home/42longin/data/wp
> - **2. Configure your .env file inside srcs/:**
> 	- DOMAIN_NAME=gongarci.42.fr
> 	- MYSQL_USER=... -> the username for the database user
> 	- MYSQL_DATABASE=... -> the name of the database to be created for WordPress
> 	- WORDPRESS_ADMIN_USER=... -> the WordPress admin username
> 	- MYSQL_PASSWORD=... -> the password for the database user
> 	- MYSQL_ROOT_PASSWORD=... -> the root password for the database
> 	- WP_ADMIN_PASSWORD=... -> the WordPress admin password
> 	- SFTP_USER=... -> the SFTP username
> 	- SFTP_PASSWORD=... -> the SFTP password
> - **3. Clone && run the repository**
> 	- git clone https://github.com/GGbass/Inception.git inception && cd inception && make

> #### **Makefile commands**
> - Build images and run containers
>	-  make 
>	-  or inside srcs/
>	-  docker compose -f srcs/docker-compose.yml build --no-cache
>	-  docker compose -f srcs/docker-compose.yml up -d
> - Stop the containers
>	-  make down
>	-  or inside srcs/
>	-  docker compose -f srcs/docker-compose.yml down


#### Accessing the services
Website: https://gongarci.42.fr

WordPress admin panel: https://gongarci.42.fr/wp-admin
SFTP: sftp -P 2222 <user>@<host>

####  Project Description & Technical Choices

Use of Docker
The project enforces the use of Docker Compose and custom Dockerfiles.
Making one Dockerfile per service allows for better separation of concerns and easier maintenance. 

The stack is composed of:

#### service NGINX
- NGINX is used as a reverse proxy to handle incoming HTTP/HTTPS requests and route
	- port: 443
	- volume: none 

#### service WordPress
- WordPress is used as the content management system (CMS) for the web application.
	- port: none (internal communication with NGINX : 9000)
	- volume: /home/gongarci/data/wp:/var/www/html
#### service MariaDB
- MariaDB is used as the database management system for storing WordPress data.
	- port: none (internal communication with WordPress : 3306)
	- volume: /home/gongarci/data/db:/var/lib/mysql

### **Comparisons tables**

#### **Virtual Machines vs Docker Containers**

| Category       | Virtual Machines (VMs)                                                                 | Docker Containers                                                                                 |
|----------------|----------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|
| **Resource Usage** | VMs require more resources as they run a full operating system.                        | Containers share the host OS kernel, making them lightweight and efficient.                       |
| **Startup Time**   | VMs can take minutes to boot up.                                                       | Containers typically start in seconds.                                                             |
| **Isolation**      | VMs provide strong isolation with separate OS instances.                               | Containers provide process‑level isolation, lighter but slightly less secure.                      |
| **Portability**    | VMs are less portable due to size and hypervisor dependencies.                         | Containers are highly portable and run anywhere Docker is available.                               |
| **Use Cases**      | Ideal for running multiple different OSes on the same hardware.                        | Ideal for microservices, CI/CD pipelines, development, and scalable deployments.                  |


#### **Secrets vs Environment Variables**

| Category            | Environment Variables                                                             | Docker Secrets                                                                                   |
|---------------------|------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------|
| **Security**            | Visible inside the container environment; not ideal for sensitive data.           | Stored as files in `/run/secrets`, not exposed in env; designed for sensitive information.       |
| **Storage**             | Typically stored in `.env` files.                                                 | Stored in separate files and **ignored by Git**.                                                 |
| **Use Case**            | Good for non‑sensitive configuration (domain, usernames, ports…).                 | Required for passwords, API keys, database credentials.                                          |
| **Management**          | Easy to modify and reload.                                                        | Requires Docker Compose configuration but provides stronger security.                            |
| **Risk**                | Can accidentally leak into logs or images.                                        | Much harder to leak; never baked into images.                                                    |


#### **Docker Network vs Host Network**

| Category        | Docker Network                                                                      | Host Network                                                                 |
|-----------------|--------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|
| **Isolation**       | Containers communicate through a private virtual network.                            | Containers share the host’s network stack directly.                           |
| **Security**        | More secure; services are isolated from the host.                                    | Less secure; services are exposed directly to the host network.               |
| **Flexibility**     | Allows custom bridges, subnets, and internal‑only communication.                     | No internal isolation; everything is on the host network.                     |
| **Use in Project**  | **Required** — the subject forbids using `network: host`.                            | **Forbidden** by the subject.                                                 |
| **Port Mapping**    | Ports must be explicitly published (e.g., `443:443`).                                | No port mapping needed; container uses host ports directly.                   |


#### Useful commands

1.- to get int into a container
```bash
docker exec -it <container_name> bash
```
2.- database access
```bash
docker exec -it <mariadb_container_name> mysql -u <MYSQL_USER> -p

- check if the database is created:
show databases;

- check users:
docker exec -it mariadb mariadb -u root -p -e "SELECT User, Host FROM mysql.user WHERE Host != 'localhost' OR User NOT IN ('root','mysql','mariadb.sys');"
```
3.- check if the WordPress files are in the volume
```bash
docker exec -it wordpress ls -l /var/www/html
```
4.- check if the database files are in the volume
```bash
docker exec -it mariadb ls -l /var/lib/mysql
```
5.- check if the NGINX configuration is correct
```bash
docker exec -it nginx nginx -t
```
6.- check if the NGINX server is running
```bash
docker exec -it nginx ps aux | grep nginx
```
7.- put down one service
```bash
docker compose -f srcs/docker-compose.yml down container_name
```
8.- delete one image
```bash
docker rmi image_name
```
9.- lunch one service
```bash
docker compose -f srcs/docker-compose.yml up -d container_name
```
10.- delete one volume
```bash
docker volume srcs_rm volume_name
```

11.- restart a container
```bash
docker-compose -f srcs/docker-compose.yml restart container_name
```

