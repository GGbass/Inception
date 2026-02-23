## TO DO

### checking which to do

>  Start with Adminer or a simple static site first, 
then add Redis cache, then FTP, and finally any custom service,
>
> -  Adminer and a static site are quick wins and help you validate networking, volumes, and service wiring before adding Redis or FTP which require more integration.
> -  Redis cache can be added after you have the basic services running, and it will allow you to test caching functionality without impacting the core services.
>
> -  FTP can be added after you have the core services running, as it may require additional configuration and integration with the other services.
> -  Custom services can be added last, as they may require more complex configuration and integration with the other services.

### Why this order (summary)
- Adminer: small, self‑contained, fast to build, helps you inspect the database and validate MariaDB volume and credentials. Low risk.

- Static site: trivial Dockerfile, tests NGINX config and extra port handling (if needed). Great for practicing volumes and routing.

- Redis cache: requires integrating with WordPress (plugin/config) and testing caching behavior — more work but high value.

- FTP server: needs careful volume mapping and security (user accounts, permissions). Slightly higher risk.

- Custom service: do last — pick something useful only after mandatory part is rock‑solid.

## check this out

 2) Static site — very quick
Why: Tests NGINX config and volume mounting without touching WordPress.

What to add

Create srcs/requirements/static/ with index.html and a tiny Dockerfile (Alpine/nginx or simple httpd).

Add service to docker-compose.yml and mount a volume to test.

3) Redis cache for WordPress — medium
Why: Real performance benefit; requires WordPress plugin or object‑cache drop‑in.

What to add

Redis service (official Redis image built from allowed base if required).

WordPress: install a Redis plugin (e.g., redis-cache) or add object-cache.php drop‑in.

Configure WP to use Redis host redis and port 6379 via .env or secrets.

Example docker-compose snippet
- yml file
```redis:
  image: redis:latest / redis:6-alpine
  container_name: redis
  restart: unless-stopped
  networks:
	- inception
  volumes:
	- redis_data:/data
```

```
Integration steps

Add Redis service.

Install plugin in WP or copy object-cache.php into WP files volume.

Set WP_REDIS_HOST=redis in .env.

Restart stack and verify cache hits.

Time estimate: 2–6 hours (depends on plugin setup and debugging).
```

4) FTP server pointing to WP volume — medium
Why: Useful for editing files directly; must handle permissions and security.

What to add

FTP service (e.g., vsftpd or pure-ftpd) in its own container with a Dockerfile based on Alpine/Debian.

Mount the WordPress files volume into the FTP container.

Create FTP user(s) whose home is the mounted WP folder; use Docker secrets for passwords.

Security notes

Avoid exposing FTP to the public; use it only on internal network or secure SFTP if possible.

Ensure file ownership and permissions match the user that PHP‑FPM uses.

Example docker-compose snippet
```ftp:
  build: ./ftp
  container_name: ftp
  restart: unless-stopped
  networks:
	- inception
  volumes:
	- wp_files:/var/www/html
  ports:
	- "21:21"
```


### how bonuses should be tested

- For Adminer: Access http://localhost:8080, connect to the MariaDB service using the credentials defined in your .env file, and verify you can see the WordPress database and its tables.
- For the static site: Access http://localhost:8081 (or the port you defined) and verify that your custom index.html page is displayed correctly.
- For Redis cache: Install a Redis caching plugin in WordPress (like "Redis Object Cache"), configure it to connect to the Redis service, and verify that caching is working by checking the plugin's status page or using Redis CLI to monitor cache hits.
- For the FTP server: Use an FTP client (like FileZilla) to connect to the FTP service using the credentials you set up, and verify that you can access and modify files in the WordPress volume.


### - How these bonuses connect (dependencies & integration)
Adminer ↔ MariaDB: direct DB connection; no changes to WP required.

Static site ↔ NGINX: NGINX can serve the static site or reverse proxy to it; useful to test TLS and vhost config.

Redis ↔ WordPress: WP must be configured to use Redis; requires plugin or drop‑in and env vars.

FTP ↔ WordPress volume: FTP container mounts the same WP files volume; must coordinate permissions with php‑fpm user.

Adminer + Redis + FTP: All can run simultaneously on the same Docker network; ensure ports and volumes are correct and secrets used for credentials.

### - Practical tips and best practices
Build your own images: Subject forbids pulling ready‑made images (except base Alpine/Debian). For Adminer/Redis you may need to write minimal Dockerfiles that FROM alpine:3.x or FROM debian:... and install the app.

Use .env and secrets: Put non‑sensitive config in .env, passwords in secrets/, and reference them in docker-compose.yml.

Avoid latest tag: Use explicit base versions or build from base images.

Test incrementally: Add one bonus service, test, then add the next.

Check logs: docker logs <service> and docker-compose logs -f are your friends.

Permissions: When sharing WP volume with FTP, ensure UID/GID alignment between containers (or use chown in entrypoint scripts).

Network: Keep everything on your inception network; do not use host networking.


### redis

[ ] Add redis service to docker-compose.yml.

[ ] Create srcs/requirements/redis/Dockerfile.

[ ] Install php-redis in WordPress Dockerfile and rebuild.

[ ] Add WP_REDIS_HOST=redis to .env.

[ ] Install/enable Redis Object Cache plugin or drop‑in. 

[ ] Verify connection and measure DB query reduction. 