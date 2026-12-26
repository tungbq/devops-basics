# Nginx beyond the basics

One Nginx reverse proxy in front of two small apps. You will try load balancing, failover, caching and rate limiting.

Read [conf/proxy.conf](./conf/proxy.conf) first: every exercise is a few lines of that file.

## Start

```bash
cd topics/nginx/advanced
docker compose up -d
```

## 1. Load balancing

```bash
for i in 1 2 3 4; do curl -s http://localhost:7081/; done
```

The answers alternate between `app1` and `app2`.

## 2. Failover

Stop one app and send the same requests again:

```bash
docker compose stop app1
for i in 1 2 3 4; do curl -s http://localhost:7081/; done
```

Every answer is now `hello from app2`: Nginx retries the other server and then skips the dead one for a while. Bring it back:

```bash
docker compose start app1
```

## 3. Caching

```bash
curl -si http://localhost:7081/cached/ | grep X-Cache-Status
curl -si http://localhost:7081/cached/ | grep X-Cache-Status
```

The first request is a `MISS`, the second a `HIT`. Wait more than 10 seconds and it becomes `EXPIRED`.

## 4. Rate limiting

```bash
for i in $(seq 1 10); do curl -s -o /dev/null -w '%{http_code} ' http://localhost:7081/limited/; done; echo
```

The first few requests return `200`, the rest `429 Too Many Requests`.

## Change the configuration without downtime

Edit `conf/proxy.conf`, test it, then reload:

```bash
docker compose exec proxy nginx -t
docker compose exec proxy nginx -s reload
```

## Try next

- Replace `least_conn` with `ip_hash` and see which server you get.
- Give one server `weight=3` and count the answers.
- Add TLS with a self-signed certificate on port 443.

## Clean up

```bash
docker compose down
```

## Reference

- [HTTP load balancing](https://docs.nginx.com/nginx/admin-guide/load-balancer/http-load-balancer/)
- [Content caching](https://docs.nginx.com/nginx/admin-guide/content-cache/content-caching/)
- [Rate limiting](https://blog.nginx.org/blog/rate-limiting-nginx)
