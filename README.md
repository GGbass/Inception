### This project has been created as part of the 42 curriculum by gongarci


# Inception


## Description

Inception is a project that focuses on containerization and orchestration using Docker and Kubernetes. The goal of this project is to create a multi-tier web application that can be deployed and managed using these technologies. The project involves building a web application, containerizing it using Docker, and then orchestrating the deployment.


> *** ### The project consists of deploying:***

> *** - 1 .- NGINX server with TLSv1.2 or TLSv1.3 ***

> - 2 .- WordPress instance running with php‑fpm

> - 3.- MariaDB database

> - 4 .- Two persistent volumes (database + WordPress files)

> - 5.- dedicated Docker network

> - 6.- Makefile that builds and orchestrates everything

### Instructions and requirements

> #### Prerequisites:
> - A Linux virtual machine

> - Docker & Docker Compose installed

> - A domain name pointing to your local IP: (gongarci.42.fr) my case.

> #### How to run the project:
> - 1.-  Clone the repository
> - git clone https://github.com/GGbass/Inception.git inception && cd inception
> - 2.-  Create the required directory structure and volumes on your host machine
> - mkdir -p /home/gongarci/data/db
> - mkdir -p /home/gongarci/data/wp

> - 3.- Add your secrets inside the secrets/ folder (ignored by git):
> - secrets/
> - ├── db_password.txt
> - ├── db_root_password.txt
> - └── credentials.txt

> #### 4.-  Configure your .env file:
> - DOMAIN_NAME=gongarci.42.fr
> - MYSQL_USER=...
> - MYSQL_DATABASE=...

### RUN it

> Build images and run containers:

>> make 
>> or inside srcs/
>> docker-compose -f srcs/docker-compose.yml build --no-cache
>> docker-compose -f srcs/docker-compose.yml up -d

> Stop the containers:
>> make down
>> or inside srcs/
>> docker-compose -f srcs/docker-compose.yml down

### Accessing the services
Website: https://gongarci.42.fr

WordPress admin panel: https://gongarci.42.fr/wp-admin

##  Project Description & Technical Choices

Use of Docker
The project enforces the use of Docker Compose and custom Dockerfiles.
As stated in the subject: “Each service has to run in a dedicated container… You also have to write your own Dockerfiles, one per service.”

The stack is composed of:

#### service NGINX
- NGINX is used as a reverse proxy to handle incoming HTTP/HTTPS requests and route
port: 443
volume: none 

#### service WordPress
- WordPress is used as the content management system (CMS) for the web application.
port: none (internal communication with NGINX : 9000)
volume: /home/gongarci/data/wp:/var/www/html
#### service MariaDB
- MariaDB is used as the database management system for storing WordPress data.
port: none (internal communication with WordPress : 3306)
volume: /home/gongarci/data/db:/var/lib/mysql