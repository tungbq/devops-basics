# Docker port is published, but curl says connection reset by peer

The shop runs in a container and `docker ps` shows its port as published. The log says it is listening. Still, nobody can open it.

**Level:** beginner. **You need:** Docker and curl.

## Start

```bash
./labs/lab.sh start docker-connection-reset
```

```text
$ curl http://localhost:18101
curl: (56) Recv failure: Connection reset by peer
```

With Docker Desktop you may see `Empty reply from server` instead.

## Your task

Make `curl http://localhost:18101` answer `The shop is open`. The files are in `labs/.work/docker-connection-reset/`. After a change, run this in that folder:

```bash
docker compose -p lab-docker-connection-reset up -d
```

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check docker-connection-reset
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Compare two requests. One from your computer, one from inside the container:

```bash
docker exec lab-docker-connection-reset-shop-1 wget -qO- http://127.0.0.1:8000
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

Read the log again. On which **address** does the shop listen?

```bash
docker logs lab-docker-connection-reset-shop-1
```

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

The shop listens on `127.0.0.1`. Inside a container that means "only this container". Docker forwards your request to the container's network address, and nothing listens there, so the connection is closed.

### Fix

Listen on all addresses of the container. In `compose.yaml`:

```yaml
LISTEN_ADDRESS: 0.0.0.0
```

The port stays private to your computer, because `ports` publishes it on `127.0.0.1` only.

To let the lab apply this fix for you: `./labs/lab.sh solve docker-connection-reset`

### How to avoid it

- Many development servers listen on `127.0.0.1` by default, for example Flask, Vite and Django's `runserver`. Set the address when you put them in a container
- Test an image through its published port, not only with `docker exec`

</details>

## Clean up

```bash
./labs/lab.sh stop docker-connection-reset
```

Read more: [Docker port publishing](https://docs.docker.com/engine/network/port-publishing/) · [Docker topic](../../topics/docker/README.md)
