# Apache HTTP Server practice

Serve content, use virtual hosts, rewrite URLs, protect a folder and proxy to an application.

**You need:** Docker and `curl`. Port 18084 must be free.

```bash
mkdir -p /tmp/httpd-practice && cd /tmp/httpd-practice
chmod 755 .
docker network create httpd-practice
docker run -d --name app --network httpd-practice hashicorp/http-echo -listen=:5678 -text=from-the-app
docker run -d --name web --network httpd-practice -p 18084:80 httpd:2.4-alpine
docker exec web sh -c 'echo "Include conf/practice.conf" >> conf/httpd.conf'
# copy practice.conf in, test it, then reload
apply() {
  docker cp practice.conf web:/usr/local/apache2/conf/practice.conf
  docker exec web httpd -t && docker exec web httpd -k graceful && sleep 2
}
sleep 2
```

## Exercise 1: Publish a page (beginner)

Make `/` return `hello from apache`.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec web sh -c 'echo "hello from apache" > htdocs/index.html'
```

</details>

**Check:**

```bash
curl -fsS http://localhost:18084/ | grep 'hello from apache'
```

## Exercise 2: Name-based virtual host (beginner)

Requests for `docs.local` must get a different site.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec web sh -c 'mkdir -p htdocs/docs && echo "documentation site" > htdocs/docs/index.html'
cat > practice.conf <<'CONF'
<VirtualHost *:80>
    DocumentRoot /usr/local/apache2/htdocs
</VirtualHost>
<VirtualHost *:80>
    ServerName docs.local
    DocumentRoot /usr/local/apache2/htdocs/docs
</VirtualHost>
CONF
apply
```

</details>

**Check:**

```bash
curl -fsS -H 'Host: docs.local' http://localhost:18084/ | grep 'documentation site'
curl -fsS http://localhost:18084/ | grep 'hello from apache'
```

## Exercise 3: Redirect an old URL (intermediate)

`/old` must answer with a permanent redirect to `/`.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i '0,/htdocs$/s#htdocs$#htdocs\n    Redirect permanent /old /#' practice.conf
apply
```

</details>

**Check:**

```bash
test "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:18084/old)" = 301
```

## Exercise 4: Password-protect a folder (intermediate)

Require a login for `/private`.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec web sh -c 'mkdir -p htdocs/private && echo secret > htdocs/private/index.html && htpasswd -bc conf/users admin practice-only'
cat >> practice.conf <<'CONF'
<Directory /usr/local/apache2/htdocs/private>
    AuthType Basic
    AuthName "Private"
    AuthUserFile /usr/local/apache2/conf/users
    Require valid-user
</Directory>
CONF
apply
```

</details>

**Check:**

```bash
test "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:18084/private/)" = 401
curl -fsS -u admin:practice-only http://localhost:18084/private/ | grep secret
```

## Exercise 5: Reverse proxy (advanced)

Forward `/api/` to the `app` container.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec web sed -i -E 's/^#(LoadModule proxy(_http)?_module)/\1/' conf/httpd.conf
sed -i '0,/htdocs$/s#htdocs$#htdocs\n    ProxyPass /api/ http://app:5678/\n    ProxyPassReverse /api/ http://app:5678/#' practice.conf
apply
```

</details>

**Check:**

```bash
curl -fsS http://localhost:18084/api/ | grep from-the-app
```

## Clean up

```bash
docker rm -f web app
docker network rm httpd-practice
cd /tmp && rm -rf /tmp/httpd-practice
```

## Go further

- [Reverse proxy guide](https://httpd.apache.org/docs/2.4/howto/reverse_proxy.html)
- [.htaccess files](https://httpd.apache.org/docs/2.4/howto/htaccess.html)
- [Caching guide](https://httpd.apache.org/docs/2.4/caching.html)
