# HAProxy beyond the basics

HAProxy in front of two web servers and one API. You will try path-based routing, active health checks, the stats page and rate limiting.

Read [conf/haproxy.cfg](./conf/haproxy.cfg) first.

## Start

```bash
cd topics/haproxy/advanced
docker compose up -d
```

## 1. Path-based routing

```bash
curl -s http://localhost:6082/
curl -s http://localhost:6082/
curl -s http://localhost:6082/api/users
```

`/` alternates between `web1` and `web2`. Anything under `/api` goes to `api`.

## 2. Stats page

Open http://localhost:8404/ to see every frontend, backend and server with its state and traffic.

## 3. Health checks

```bash
docker compose stop web1
sleep 8
for i in 1 2 3 4; do curl -s http://localhost:6082/; done
```

Only `web2` answers, and the stats page shows `web1` in red. HAProxy noticed by itself, before any client request failed on it. Bring it back:

```bash
docker compose start web1
```

## 4. Rate limiting

Wait 10 seconds so earlier requests stop counting, then:

```bash
for i in $(seq 1 30); do curl -s -o /dev/null -w '%{http_code} ' http://localhost:6082/; done; echo
```

After 20 requests the answer becomes `429`.

## Check a configuration before using it

```bash
docker compose run --rm haproxy haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg
```

## Try next

- Add `backup` to the `web2` line and see when it receives traffic.
- Change `balance roundrobin` to `balance source`.
- Protect the stats page with `stats auth user:password`.

## Clean up

```bash
docker compose down
```

## Reference

- [Health checks](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/reliability/health-checks/)
- [ACLs and routing](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/proxying-essentials/custom-rules/acls/)
- [Configuration manual](https://docs.haproxy.org/)
