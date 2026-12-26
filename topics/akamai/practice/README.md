# Akamai practice

Akamai itself needs a contract, but the caching ideas behind any CDN can be practised locally. Here Nginx plays the edge server in front of a small origin.

**You need:** Docker and `curl`. Port 18088 must be free. The configuration is Nginx's, not Akamai's: map each idea to Property Manager behaviors with the links below.

```bash
mkdir -p /tmp/cdn-practice && cd /tmp/cdn-practice
mkdir conf && chmod 755 . conf
cat > origin.conf <<'CONF'
server {
    listen 8080;
    default_type text/plain;
    location / { return 200 "origin $request_id $args\n"; }
}
CONF
cat > conf/default.conf <<'CONF'
proxy_cache_path /tmp/cache keys_zone=edge:1m;
server {
    listen 80;
    location / {
        proxy_pass http://origin:8080;
        add_header X-Cache $upstream_cache_status;
    }
}
CONF
docker network create cdn-practice
docker run -d --name origin --network cdn-practice -v "$PWD/origin.conf:/etc/nginx/conf.d/default.conf:ro" nginx:alpine
docker run -d --name edge --network cdn-practice -p 127.0.0.1:18088:80 -v "$PWD/conf:/etc/nginx/conf.d:ro" nginx:alpine
sleep 2
get() { curl -fsS -D headers "http://localhost:18088$1" "${@:2}"; }
status() { grep -i '^x-cache' headers | tr -d '\r' | awk '{print $2}'; }
reload() { docker exec edge nginx -s reload; sleep 2; }
```

## Exercise 1: Cache at the edge (beginner)

Cache successful responses for 10 minutes.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's/proxy_pass http:\/\/origin:8080;/&\n        proxy_cache edge;\n        proxy_cache_valid 200 10m;/' conf/default.conf
reload
```

</details>

**Check:** the second request is served by the edge, with the same body.

```bash
first=$(get /a); test "$(status)" = MISS
second=$(get /a); test "$(status)" = HIT
test "$first" = "$second"
```

## Exercise 2: Cache key (intermediate)

Tracking parameters such as `?utm=x` must not create new cache entries.

<details markdown="1">
<summary>Solution</summary>

The default key includes the query string. Use only the path.

```bash
sed -i 's/proxy_cache edge;/&\n        proxy_cache_key $uri;/' conf/default.conf
reload
```

</details>

**Check:**

```bash
get '/b?utm=one' >/dev/null
get '/b?utm=two' >/dev/null; test "$(status)" = HIT
```

## Exercise 3: Never cache logged-in pages (intermediate)

Requests with a `session` cookie must go to the origin every time.

<details markdown="1">
<summary>Solution</summary>

Both directives matter: one stops reading from the cache, the other stops storing private responses in it.

```bash
sed -i 's/proxy_cache_key \$uri;/&\n        proxy_cache_bypass $cookie_session;\n        proxy_no_cache $cookie_session;/' conf/default.conf
reload
```

</details>

**Check:**

```bash
get /account -b session=alice >/dev/null; test "$(status)" = BYPASS
get /account >/dev/null; test "$(status)" = MISS
```

## Exercise 4: Serve stale when the origin is down (advanced)

With a very short TTL, keep serving the old copy during an outage.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's/proxy_cache_valid 200 10m;/proxy_cache_valid 200 2s;\n        proxy_cache_use_stale error timeout updating http_502 http_503;/' conf/default.conf
reload
get /c >/dev/null
docker stop origin >/dev/null
sleep 3
```

</details>

**Check:**

```bash
get /c | grep origin
test "$(status)" = STALE
docker start origin >/dev/null; sleep 2
```

## Exercise 5: Purge (advanced)

Content changed at the origin. Force the edge to fetch it again.

<details markdown="1">
<summary>Solution</summary>

On a real CDN you call its purge API. Here, delete the stored objects.

```bash
sed -i 's/proxy_cache_valid 200 2s;/proxy_cache_valid 200 10m;/' conf/default.conf
reload
get /d >/dev/null; get /d >/dev/null
docker exec edge sh -c 'rm -rf /tmp/cache/*'
```

</details>

**Check:**

```bash
get /d >/dev/null; test "$(status)" = MISS
```

## Clean up

```bash
docker rm -f -v edge origin
docker network rm cdn-practice
cd /tmp && rm -rf /tmp/cdn-practice
```

## Go further

This is the practice document resources for Akamai topic

### Akamai CDN

- Working with Property Manager: https://techdocs.akamai.com/property-mgr/docs/know-your-around
- How to map your domain to a property: https://techdocs.akamai.com/property-mgr/docs/redirect-users-edge-servers
- How to add your origin server: https://techdocs.akamai.com/property-mgr/docs/add-an-origin-server-to-your-property

### Akamai Storage

- Working with NetStorage: https://techdocs.akamai.com/netstorage/docs/welcome-to-netstorage
