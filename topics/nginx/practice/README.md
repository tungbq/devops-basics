# Nginx practice

Serve files, then add a reverse proxy, load balancing and rate limiting.

**You need:** Docker and `curl`. Port 18081 must be free.

```bash
mkdir -p /tmp/nginx-practice/html && cd /tmp/nginx-practice
chmod 755 . html
echo "<h1>it works</h1>" > html/index.html
docker network create nginx-practice
docker run -d --name app-a --network nginx-practice hashicorp/http-echo -listen=:5678 -text=A
docker run -d --name app-b --network nginx-practice hashicorp/http-echo -listen=:5678 -text=B
echo 'server { listen 80; }' > default.conf
docker run -d --name web --network nginx-practice -p 18081:80 \
  -v "$PWD/html:/usr/share/nginx/html:ro" -v "$PWD:/etc/nginx/conf.d:ro" nginx:alpine
# test the config, then reload without downtime
reload() { docker exec web nginx -t && docker exec web nginx -s reload && sleep 2; }
sleep 2
```

Edit `default.conf` for each exercise, then call `reload`.

## Exercise 1: Serve a static site (beginner)

Serve `html/index.html` at `/`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > default.conf <<'CONF'
server {
    listen 80;
    root /usr/share/nginx/html;
}
CONF
reload
```

</details>

**Check:**

```bash
curl -fsS http://localhost:18081/ | grep -q 'it works'
```

## Exercise 2: Reverse proxy (beginner)

Send requests under `/api/` to `app-a` on port 5678.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > default.conf <<'CONF'
server {
    listen 80;
    root /usr/share/nginx/html;

    location /api/ {
        proxy_pass http://app-a:5678/;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
CONF
reload
```

</details>

**Check:**

```bash
test "$(curl -fsS http://localhost:18081/api/)" = A
```

## Exercise 3: Load balance two backends (intermediate)

Make `/api/` alternate between `app-a` and `app-b`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > default.conf <<'CONF'
upstream apps {
    server app-a:5678;
    server app-b:5678;
}
server {
    listen 80;
    root /usr/share/nginx/html;
    location /api/ { proxy_pass http://apps/; }
}
CONF
reload
```

</details>

**Check:** both backends answer.

```bash
for i in 1 2 3 4 5 6; do curl -fsS http://localhost:18081/api/; done > hits
grep -qx A hits && grep -qx B hits
```

## Exercise 4: Survive a dead backend (intermediate)

Stop `app-a`. Clients must keep getting answers.

<details markdown="1">
<summary>Solution</summary>

Open source Nginx retries the next server in the `upstream` block by default. A short connect timeout makes the failover quick.

```bash
sed -i 's#location /api/ { proxy_pass http://apps/; }#location /api/ { proxy_pass http://apps/; proxy_connect_timeout 1s; }#' default.conf
reload
docker stop app-a
```

</details>

**Check:**

```bash
for i in 1 2 3 4; do test "$(curl -fsS http://localhost:18081/api/)" = B; done
```

## Exercise 5: Rate limit an endpoint (advanced)

Allow one request per second on `/api/`, and answer `429` above that.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > default.conf <<'CONF'
limit_req_zone $binary_remote_addr zone=api:1m rate=1r/s;
server {
    listen 80;
    root /usr/share/nginx/html;
    location /api/ {
        limit_req zone=api;
        limit_req_status 429;
        proxy_pass http://app-b:5678/;
    }
}
CONF
reload
```

</details>

**Check:** a burst gets rejected.

```bash
for i in 1 2 3 4 5; do curl -s -o /dev/null -w '%{http_code}\n' http://localhost:18081/api/; done > codes
grep -qx 429 codes
```

## Clean up

```bash
docker rm -f web app-a app-b
docker network rm nginx-practice
cd /tmp && rm -rf /tmp/nginx-practice
```

## Go further

- [HTTP load balancing](https://nginx.org/en/docs/http/load_balancing.html)
- [Reverse proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy/)

## Next: repair something broken

Try the break-and-fix labs: [502 after every deployment](../../../labs/nginx-502-after-deploy/README.md) and [a certificate nobody trusts](../../../labs/tls-missing-intermediate/README.md).
