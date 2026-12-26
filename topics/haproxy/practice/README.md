# HAProxy practice

Balance traffic, check backend health, route by path and watch statistics.

**You need:** Docker and `curl`. Port 18083 must be free.

```bash
mkdir -p /tmp/haproxy-practice && cd /tmp/haproxy-practice
chmod 755 .
docker network create haproxy-practice
for n in a b c; do
  docker run -d --name "be-$n" --network haproxy-practice hashicorp/http-echo -listen=:5678 -text="$n"
done
cat > base.cfg <<'CFG'
defaults
  mode http
  timeout connect 2s
  timeout client 10s
  timeout server 10s
frontend web
  bind :80
CFG
cp base.cfg haproxy.cfg
printf '  default_backend apps\nbackend apps\n  server a be-a:5678\n' >> haproxy.cfg
docker run -d --name lb --network haproxy-practice -p 18083:80 -v "$PWD:/usr/local/etc/haproxy:ro" haproxy:3.2-alpine
# validate the file, then restart with it
apply() { docker exec lb haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg && docker restart lb >/dev/null && sleep 4; }
get() { curl -fsS "http://localhost:18083$1"; }
sleep 3
```

## Exercise 1: Round robin (beginner)

Balance requests evenly over `be-a` and `be-b`.

<details markdown="1">
<summary>Solution</summary>

```bash
cp base.cfg haproxy.cfg
cat >> haproxy.cfg <<'CFG'
  default_backend apps
backend apps
  balance roundrobin
  server a be-a:5678
  server b be-b:5678
CFG
apply
```

</details>

**Check:**

```bash
for i in 1 2 3 4; do get /; done > hits
test "$(grep -c '^a$' hits)" -eq 2 && test "$(grep -c '^b$' hits)" -eq 2
```

## Exercise 2: Health checks (beginner)

When a backend dies, HAProxy must stop sending it traffic.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's/:5678$/:5678 check inter 1s fall 2/' haproxy.cfg
apply
docker stop be-a
sleep 4
```

</details>

**Check:** only `b` answers.

```bash
for i in 1 2 3 4; do test "$(get /)" = b; done
docker start be-a
```

## Exercise 3: Route by path (intermediate)

Send `/api` to `be-c`, and everything else to the other two.

<details markdown="1">
<summary>Solution</summary>

```bash
cp base.cfg haproxy.cfg
cat >> haproxy.cfg <<'CFG'
  acl is_api path_beg /api
  use_backend api if is_api
  default_backend apps
backend apps
  server a be-a:5678 check
  server b be-b:5678 check
backend api
  server c be-c:5678 check
CFG
apply
```

</details>

**Check:**

```bash
test "$(get /api/users)" = c
test "$(get /home)" != c
```

## Exercise 4: Canary with weights (intermediate)

Send about 10% of the traffic to `be-c`, the new version.

<details markdown="1">
<summary>Solution</summary>

```bash
cp base.cfg haproxy.cfg
cat >> haproxy.cfg <<'CFG'
  default_backend apps
backend apps
  balance roundrobin
  server stable be-a:5678 check weight 90
  server canary be-c:5678 check weight 10
CFG
apply
```

</details>

**Check:**

```bash
for i in $(seq 1 100); do get /; done > hits
test "$(grep -c '^c$' hits)" -eq 10
```

## Exercise 5: Statistics page (advanced)

Expose HAProxy's statistics under `/stats`, protected by a password.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's#  bind :80#  bind :80\n  stats enable\n  stats uri /stats\n  stats auth admin:practice-only#' haproxy.cfg
apply
```

</details>

**Check:**

```bash
test "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:18083/stats)" = 401
curl -fsS -u admin:practice-only 'http://localhost:18083/stats;csv' | grep '^apps,canary,'
```

## Clean up

```bash
docker rm -f lb be-a be-b be-c
docker network rm haproxy-practice
cd /tmp && rm -rf /tmp/haproxy-practice
```

## Go further

- [HAProxy configuration manual](https://docs.haproxy.org/)
- A Compose lab in this repo: [basics/](../basics/)
