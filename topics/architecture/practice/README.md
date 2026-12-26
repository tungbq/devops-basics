# Architecture practice

Reason about availability, then see redundancy and caching work.

**You need:** Docker, Python 3 and `curl`. Port 18089 must be free.

```bash
mkdir -p /tmp/arch-practice && cd /tmp/arch-practice
chmod 755 .
```

## Exercise 1: Availability in series (beginner)

A request needs a load balancer (99.99%), an app (99.9%) and a database (99.95%). What is the availability of the whole path?

<details markdown="1">
<summary>Solution</summary>

Multiply: every part must work.

```bash
python3 -c 'print(round(0.9999 * 0.999 * 0.9995 * 100, 2))' > series.txt
```

</details>

**Check:**

```bash
grep -x 99.84 series.txt
```

## Exercise 2: Add redundancy (beginner)

Run two copies of the app. What is the availability of the path now, assuming failures are independent?

<details markdown="1">
<summary>Solution</summary>

The pair fails only when both copies fail. The database is now the weakest part.

```bash
python3 -c 'app = 1 - (1 - 0.999) ** 2; print(round(0.9999 * app * 0.9995 * 100, 2))' > parallel.txt
```

</details>

**Check:**

```bash
grep -x 99.94 parallel.txt
```

## Exercise 3: Error budget (intermediate)

How many minutes of downtime does a 99.9% objective allow in 30 days?

<details markdown="1">
<summary>Solution</summary>

```bash
python3 -c 'print(round(30 * 24 * 60 * 0.001, 1))' > budget.txt
```

</details>

**Check:**

```bash
grep -x 43.2 budget.txt
```

## Exercise 4: Remove a single point of failure (intermediate)

Put two web servers behind a load balancer, stop one, and keep serving.

<details markdown="1">
<summary>Solution</summary>

```bash
docker network create arch-practice
for n in web1 web2; do docker run -d --name $n --network arch-practice nginx:alpine; done
cat > lb.conf <<'CONF'
upstream web { server web1; server web2; }
server {
    listen 80;
    location / { proxy_pass http://web; proxy_connect_timeout 1s; add_header X-Served-By $upstream_addr; }
}
CONF
docker run -d --name lb --network arch-practice -p 127.0.0.1:18089:80 -v "$PWD/lb.conf:/etc/nginx/conf.d/default.conf:ro" nginx:alpine
sleep 2
docker stop web1
```

</details>

**Check:** every request still succeeds.

```bash
for i in $(seq 1 6); do curl -fsS -o /dev/null http://localhost:18089; done
```

The load balancer is now the single point of failure. Production systems run more than one.

## Exercise 5: Record the decision (advanced)

Write a short architecture decision record for the change you just made.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > adr-001.md <<'MD'
# Run two web servers behind a load balancer

## Context
One server means any crash or upgrade is an outage.

## Decision
Run two identical, stateless servers behind a load balancer.

## Consequences
Upgrades can be done one server at a time. Sessions must not live on a server.
We pay for a second server, and the load balancer needs its own redundancy.
MD
```

</details>

**Check:**

```bash
for h in Context Decision Consequences; do grep -qx "## $h" adr-001.md; done
```

## Clean up

```bash
docker rm -f -v lb web1 web2
docker network rm arch-practice
cd /tmp && rm -rf /tmp/arch-practice
```

## Go further

- [Azure Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/)
- [AWS Well-Architected](https://aws.amazon.com/architecture/well-architected/)
- [Google SRE books](https://sre.google/books/)
