# nginx config — full breakdown (`srcs/requirements/nginx/config/default.conf`)

nginx reads this file and builds **three server blocks** — three virtual servers, each matching
different conditions. Think of it as a chain of `if` checks: nginx reads the incoming request,
matches it against each block in order, and uses the first match.

---

## Server Block 1 — Kill all plain HTTP

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name _;
    return 444;
}
```

**`listen 80;`** — bind to IPv4 port 80 (plain HTTP)

**`listen [::]:80;`** — same but for IPv6. `[::]` is IPv6 notation for "all interfaces". Always
pair these together or you'll miss IPv6 clients.

**`server_name _;`** — the underscore `_` is a catch-all wildcard. It matches **any** hostname
that no other block claims. If someone hits your IP on port 80 with any domain, this block handles
it.

**`return 444;`** — nginx-specific code meaning *"close the TCP connection immediately with no
response at all"*. Not a real HTTP code — nginx just drops the socket. This is harsher than a
301 redirect and is used to silently reject bots scanning for HTTP endpoints.

> *"We don't redirect HTTP to HTTPS here — we simply refuse the connection. Only HTTPS is
> accepted."*

---

## Server Block 2 — Kill unknown HTTPS domains

```nginx
server {
    listen 443 ssl default_server;
    listen [::]:443 ssl default_server;
    server_name _;
    ssl_certificate     /etc/nginx/ssl/gongarci.crt;
    ssl_certificate_key /etc/nginx/ssl/gongarci.key;
    index index.html;
    return 404;
}
```

**`listen 443 ssl`** — bind to port 443 and activate SSL/TLS processing on this socket. Without
`ssl` here nginx would accept the connection but not do the TLS handshake — the browser would get
garbage.

**`default_server`** — if no other server block's `server_name` matches the request's `Host:`
header, this block handles it. Only one block can be `default_server` per port.

**Why does this block need `ssl_certificate`?** — The TLS handshake (where the cert is exchanged)
happens **before** nginx reads the `Host:` header to decide which server block to use. So every
block listening on 443 must have a cert, even the catch-all one.

**`return 404;`** — anyone hitting `https://randomdomain.com` pointing at your IP gets a 404.
Combined with block 1, nothing gets through except the correct domain on HTTPS.

---

## Server Block 3 — The real server

```nginx
server {
    listen 443 ssl;
    listen [::]:443 ssl;
    server_name gongarci.42.fr;
```

**`server_name gongarci.42.fr;`** — this block only activates when the `Host:` header in the
request is exactly `gongarci.42.fr`. All real traffic goes here.

---

### SSL configuration

```nginx
ssl_certificate     /etc/nginx/ssl/gongarci.crt;
ssl_certificate_key /etc/nginx/ssl/gongarci.key;
ssl_protocols       TLSv1.2 TLSv1.3;
ssl_ciphers         HIGH:!aNULL:!MD5;
ssl_prefer_server_ciphers on;
```

**`ssl_certificate`** — path to the `.crt` file (the public certificate sent to the browser
during the handshake)

**`ssl_certificate_key`** — path to the `.key` file (the private key, never sent to anyone,
used to decrypt what the browser encrypts with the cert)

**`ssl_protocols TLSv1.2 TLSv1.3;`** — whitelist only these two protocol versions. TLS 1.0 and
1.1 are broken and deprecated. The 42 subject specifically requires TLSv1.2 or TLSv1.3.

**`ssl_ciphers HIGH:!aNULL:!MD5;`** — the cipher suite controls **which encryption algorithm**
is used after the handshake. `HIGH` = strong ciphers only. `!aNULL` = exclude anonymous (no
authentication). `!MD5` = exclude MD5-based (broken hash). The `!` prefix means "exclude this".

**`ssl_prefer_server_ciphers on;`** — when client and server both support multiple ciphers, use
the server's preference order, not the client's. Prevents a client from forcing a weaker cipher.

---

### Document root and index

```nginx
root /var/www/html;
index index.php index.html index.htm;
```

**`root`** — the base directory for all file lookups. When nginx gets a request for
`/wp-login.php`, it looks for `/var/www/html/wp-login.php`. This is the shared volume mount where
wordpress installed its files.

**`index`** — when a directory is requested (e.g. `https://gongarci.42.fr/`), nginx tries these
filenames in order. It'll look for `index.php` first, then `index.html`, then `index.htm`.
WordPress's `index.php` is found first, so it handles everything.

---

### Location Block 1 — Static site

```nginx
location /static {
    alias /var/www/static;
    index index.html;
    try_files $uri $uri/ =404;
}
```

**`location /static`** — matches any request starting with `/static`. Exact prefix match.

**`alias /var/www/static;`** — replaces `/static` in the path with `/var/www/static`. So a
request for `/static/index.html` maps to `/var/www/static/index.html`.

The difference between `alias` and `root`:
- `root /var/www/static` → request `/static/x` maps to `/var/www/static/static/x` (doubles the
  path)
- `alias /var/www/static` → request `/static/x` maps to `/var/www/static/x` (correct)

**`try_files $uri $uri/ =404;`** — try the exact file (`$uri`), then as a directory (`$uri/`),
then return 404 if neither exists. `$uri` is a built-in variable holding the request path.

---

### Location Block 2 — WordPress root

```nginx
location / {
    try_files $uri $uri/ /index.php?$args;
}
```

This is the **WordPress permalink handler** — the most important location block.

**`try_files $uri $uri/ /index.php?$args;`** — three attempts in order:
1. `$uri` — does the exact file exist? (e.g. `/wp-content/upload/image.jpg` → serve it directly)
2. `$uri/` — does a directory exist? (e.g. `/wp-admin/` → serve its index)
3. `/index.php?$args` — fallback: pass everything to WordPress's front controller

The third step is what makes WordPress URLs like `/about/` or `/2026/03/post-title/` work — none
of those are real files, they're WordPress routes. `$args` passes the original query string
(everything after `?`) along.

---

### Location Block 3 — PHP execution

```nginx
location ~ \.php$ {
    try_files $uri =404;
    fastcgi_pass    wordpress:9000;
    fastcgi_index   index.php;
    include         /etc/nginx/fastcgi_params;
    fastcgi_param   SCRIPT_FILENAME $document_root$fastcgi_script_name;
    fastcgi_param   PATH_INFO       $fastcgi_path_info;
    fastcgi_param   HTTPS           on;
}
```

**`location ~ \.php$`** — `~` means **regex match** (case-sensitive). `\.php$` matches any URL
ending in `.php`. The backslash escapes the dot (otherwise `.` means "any character" in regex).

**`try_files $uri =404;`** — before passing to PHP, check the file actually exists. Without this,
nginx would happily ask PHP to execute `/nonexistent.php` which is a security risk (allows probing
for files).

**`fastcgi_pass wordpress:9000;`** — instead of serving the file itself, forward the request to
the **FastCGI** server at `wordpress:9000`. FastCGI is a protocol for nginx to talk to PHP-FPM.
`wordpress` resolves via Docker DNS to the wordpress container.

> *"nginx does not execute PHP. It speaks the FastCGI protocol to PHP-FPM which executes the
> PHP and sends the result back to nginx which sends it to the browser."*

**`fastcgi_index index.php;`** — if a FastCGI request targets a directory, use `index.php` as
the default file.

**`include /etc/nginx/fastcgi_params;`** — loads a file with ~20 standard variables that PHP-FPM
expects (like `REQUEST_METHOD`, `QUERY_STRING`, `SERVER_NAME`, etc.). Alpine's nginx ships this
file pre-built.

**`fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;`** — tells PHP-FPM the
**full filesystem path** of the PHP file to execute. `$document_root` = `/var/www/html`,
`$fastcgi_script_name` = `/index.php` → PHP gets `/var/www/html/index.php`. Without this PHP
doesn't know what file to run.

**`fastcgi_param PATH_INFO $fastcgi_path_info;`** — passes any extra path after the `.php`
filename (e.g. `/index.php/some/path` → `PATH_INFO=/some/path`). Some WordPress plugins use this.

**`fastcgi_param HTTPS on;`** — tells PHP that the original connection was HTTPS. Without this
`$_SERVER['HTTPS']` is empty inside PHP, so WordPress thinks it's on HTTP and generates `http://`
URLs — causing redirect loops because WordPress then redirects back to `https://`.

---

### Logs

```nginx
error_log  /var/log/nginx/error.log;
access_log /var/log/nginx/access.log;
```

**`error_log`** — where nginx writes errors (startup failures, 502s, config problems). This is
what you read with `docker logs nginx` — Alpine's nginx symlinks this to stdout.

**`access_log`** — logs every single HTTP request: IP, timestamp, method, URL, status code, bytes
sent. One line per request.
