# Step 2: Run the app the same way everywhere with Docker

Your app needs Python. Another computer has a different version, or none. A **container image** packs the app with everything it needs, so it runs the same everywhere.

## Describe the image

A `Dockerfile` is the recipe:

```bash
cd ~/devops-path
cat > Dockerfile <<'DOCKER'
FROM python:3.14-alpine
ARG VERSION=dev
ENV VERSION=$VERSION PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .
USER 1000
EXPOSE 8080
CMD ["python", "app.py"]
DOCKER
```

| Line | Why |
| :-- | :-- |
| `FROM` | Start from a small Linux with Python inside |
| `ARG`, `ENV` | The version is chosen when the image is created, and the app can read it |
| `COPY` | Only the app goes in. No tests, no Git history |
| `USER 1000` | The app does not run as administrator. If somebody breaks in, they can do less |
| `CMD` | What to start |

## Create it and run it

```bash
docker build -t hello:1.0.0 --build-arg VERSION=1.0.0 .
docker run -d --name hello -p 8080:8080 hello:1.0.0
sleep 1
curl http://localhost:8080
```

```text
Hello from version 1.0.0
```

An **image** is the packed app. A **container** is one running copy of it. `-p 8080:8080` connects a port of your computer to a port of the container. Without it, nobody can reach the app.

## Look inside

These four commands answer most questions about a container:

```bash
docker ps                      # what is running?
docker logs hello              # what did it say?
docker exec hello id           # which user is it? (run any command inside)
docker stats --no-stream hello # how much memory does it use?
```

## A container forgets

Everything a container writes is gone when you remove it. See for yourself:

```bash
docker exec hello sh -c 'echo important > /tmp/note'
docker rm -f hello
docker run -d --name hello -p 8080:8080 hello:1.0.0
sleep 1
docker exec hello cat /tmp/note || echo "The note is gone"
```

That is useful: a new copy is always clean. Data that must stay belongs in a database or a [volume](../topics/docker/practice/README.md#exercise-2-keep-data-after-the-container-is-gone-beginner).

**Check:** the app answers, and it does not run as administrator (user 0).

```bash
curl -fsS http://localhost:8080 | grep -qx 'Hello from version 1.0.0'
test "$(docker exec hello id -u)" = 1000
```

Save your work:

```bash
docker rm -f hello
git add Dockerfile
git commit -m "feat: pack the app as a container image"
```

## What you learned

- An image is the packed app, a container is a running copy
- Give every image a version. `latest` does not tell you what is running
- Containers are thrown away and replaced, not repaired

**Go deeper:** [Docker topic](../topics/docker/README.md) · Repair a real one: [the port is published, but the connection is reset](../labs/docker-connection-reset/README.md)

**Next:** [Step 3: Checks](./03-checks.md)
