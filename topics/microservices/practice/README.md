# Microservices practice

Run two services behind a gateway, then deal with the problems that splitting an application creates.

**You need:** Docker with Compose, and `curl`. Port 18087 must be free.

```bash
mkdir -p /tmp/ms-practice && cd /tmp/ms-practice
chmod 755 .
cat > service.py <<'PY'
import json, os, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

NAME = os.environ["NAME"]

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        request_id = self.headers.get("X-Request-ID", "none")
        print(f"{NAME} request_id={request_id} path={self.path}", flush=True)
        body = {"service": NAME}
        if NAME == "orders":
            try:
                req = urllib.request.Request("http://users:8000/", headers={"X-Request-ID": request_id})
                body["user"] = json.load(urllib.request.urlopen(req, timeout=1))
            except OSError:
                body["user"] = "unavailable"
        data = json.dumps(body).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass

ThreadingHTTPServer(("", 8000), Handler).serve_forever()
PY
cat > nginx.conf <<'CONF'
server {
    listen 80;
    resolver 127.0.0.11 valid=2s;
    location /orders { set $up http://orders:8000; proxy_pass $up; proxy_set_header X-Request-ID $request_id; }
    location /users  { set $up http://users:8000;  proxy_pass $up; proxy_set_header X-Request-ID $request_id; }
}
CONF
get() { curl -fsS "http://localhost:18087$1"; echo; }
```

## Exercise 1: Compose the system (beginner)

Run `users`, `orders` and an Nginx gateway. Only the gateway may publish a port.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > compose.yaml <<'YAML'
name: ms-practice
x-service: &service
  image: python:3.13-alpine
  volumes: ["./service.py:/service.py:ro"]
  command: ["python", "/service.py"]
services:
  users:
    <<: *service
    environment: {NAME: users}
  orders:
    <<: *service
    environment: {NAME: orders}
  gateway:
    image: nginx:alpine
    volumes: ["./nginx.conf:/etc/nginx/conf.d/default.conf:ro"]
    ports: ["127.0.0.1:18087:80"]
YAML
docker compose up -d
sleep 4
```

</details>

**Check:** `orders` answers with data it fetched from `users`.

```bash
get /orders | grep '"user": {"service": "users"}'
```

## Exercise 2: Follow one request (beginner)

Find the same request in the logs of both services.

<details markdown="1">
<summary>Solution</summary>

The gateway creates `X-Request-ID` and each service passes it on. This is the idea behind distributed tracing.

```bash
get /orders >/dev/null
sleep 1
docker compose logs --no-log-prefix orders users > trace.log
id=$(grep '^orders request_id=' trace.log | tail -1 | sed 's/.*request_id=\([^ ]*\).*/\1/')
```

</details>

**Check:**

```bash
grep "^users request_id=$id " trace.log
```

## Exercise 3: Survive a dependency failure (intermediate)

Stop `users`. `orders` must still answer.

<details markdown="1">
<summary>Solution</summary>

The one second timeout and the fallback value in `service.py` do the work. Without them, one broken service would take its callers down too.

```bash
docker compose stop users
```

</details>

**Check:**

```bash
get /orders | grep '"user": "unavailable"'
docker compose start users
sleep 3
```

## Exercise 4: Scale one service (intermediate)

Run three copies of `users` and show that the work is shared.

<details markdown="1">
<summary>Solution</summary>

```bash
docker compose up -d --scale users=3
sleep 5
for i in $(seq 1 30); do get /users >/dev/null; sleep 0.2; done
docker compose logs users > users.log
```

</details>

**Check:** more than one copy served requests.

```bash
test "$(grep 'path=/users' users.log | cut -d'|' -f1 | sort -u | wc -l)" -gt 1
```

## Exercise 5: Health checks and start order (advanced)

Make `orders` start only once `users` is able to answer.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > compose.override.yaml <<'YAML'
services:
  users:
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://127.0.0.1:8000/"]
      interval: 2s
      retries: 10
  orders:
    depends_on:
      users:
        condition: service_healthy
YAML
docker compose down
docker compose up -d
sleep 3
```

</details>

**Check:**

```bash
docker compose ps users | grep healthy
get /orders | grep '"service": "users"'
```

## Clean up

```bash
docker compose down
cd /tmp && rm -rf /tmp/ms-practice
```

## Go further

- A Kubernetes demo in this repo: [basics/](../basics/)
- [Microservices architecture on Azure](https://learn.microsoft.com/en-us/azure/architecture/microservices/)
