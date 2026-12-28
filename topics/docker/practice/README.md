# Docker practice

Go from running a container to a small, multi-stage, non-root image.

**You need:** Docker Engine or Docker Desktop, and `curl`. Port 18080 must be free.

```bash
mkdir -p /tmp/docker-practice && cd /tmp/docker-practice
```

## Exercise 1: Run and inspect a web server (beginner)

Start nginx in the background on port 18080, request the page, then read its logs.

<details markdown="1">
<summary>Solution</summary>

```bash
docker run -d --name practice-web -p 18080:80 nginx:alpine
sleep 2
curl -fsS http://localhost:18080 >/dev/null
docker logs practice-web
```

</details>

**Check:** the request appears in the logs.

```bash
docker logs practice-web 2>&1 | grep -q 'GET / HTTP'
docker rm -f practice-web
```

## Exercise 2: Keep data after the container is gone (beginner)

Write a file into a named volume from one container and read it from another.

<details markdown="1">
<summary>Solution</summary>

```bash
docker volume create practice-data
docker run --rm -v practice-data:/data alpine sh -c 'echo persisted > /data/note'
```

</details>

**Check:**

```bash
docker run --rm -v practice-data:/data alpine cat /data/note | grep -qx persisted
```

## Exercise 3: Let containers talk by name (intermediate)

Create a network, start a server on it, and reach it from a second container using its name.

<details markdown="1">
<summary>Solution</summary>

```bash
docker network create practice-net
docker run -d --name practice-api --network practice-net nginx:alpine
sleep 2
```

</details>

**Check:** no published port is needed inside the network.

```bash
docker run --rm --network practice-net alpine wget -qO- http://practice-api | grep -qi nginx
```

## Exercise 4: Multi-stage build, non-root user (intermediate)

Build a Go program into an image smaller than 20 MB that does not run as root.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > main.go <<'GO'
package main

import "fmt"

func main() { fmt.Println("hello from a tiny image") }
GO
cat > Dockerfile <<'DOCKER'
FROM golang:1-alpine AS build
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -o /app main.go

FROM scratch
COPY --from=build /app /app
USER 10001
ENTRYPOINT ["/app"]
DOCKER
docker build -t practice-tiny .
```

</details>

**Check:**

```bash
docker run --rm practice-tiny | grep -q 'tiny image'
test "$(docker image inspect practice-tiny --format '{{.Size}}')" -lt 20000000
test "$(docker image inspect practice-tiny --format '{{.Config.User}}')" = 10001
```

## Exercise 5: Debug a container that keeps exiting (advanced)

This container stops at once. Find out why from Docker alone, then run it correctly.

```bash
docker run -d --name practice-broken alpine sh -c 'test -n "$DB_HOST" || { echo "DB_HOST is not set" >&2; exit 3; }; sleep 60'
sleep 2
```

<details markdown="1">
<summary>Solution</summary>

```bash
docker inspect practice-broken --format '{{.State.ExitCode}}'   # 3
docker logs practice-broken                                     # DB_HOST is not set
docker rm practice-broken
docker run -d --name practice-broken -e DB_HOST=db alpine sh -c 'test -n "$DB_HOST" || exit 3; sleep 60'
sleep 2
```

</details>

**Check:**

```bash
test "$(docker inspect practice-broken --format '{{.State.Running}}')" = true
```

## Clean up

```bash
docker rm -f practice-api practice-broken
docker network rm practice-net
docker volume rm practice-data
docker rmi practice-tiny
rm -rf /tmp/docker-practice
```

## Go further

- [Docker workshop](https://docs.docker.com/get-started/workshop/)
- [Containerize a .NET app](https://learn.microsoft.com/en-us/dotnet/core/docker/build-container?tabs=linux&pivots=dotnet-9-0)

## Next: repair something broken

Try the break-and-fix labs: [connection reset by peer](../../../labs/docker-connection-reset/README.md) and [exit code 137](../../../labs/docker-exit-code-137/README.md).
