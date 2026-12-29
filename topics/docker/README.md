# Docker

Docker packs an app together with everything it needs, so it runs the same on your laptop, in a test, and on a server.

<!-- tested -->

## In short

Without Docker, every computer needs the right language version, the right libraries and the right settings. One difference, and the app fails there but not here. With Docker you create one **image** and start it anywhere as a **container**.

A container is not a virtual machine. It is a normal process that sees only its own files, network and processes, while it shares the Linux kernel with the host. That is why it starts in less than a second.

```mermaid
flowchart LR
  F[Dockerfile] -- build --> I[Image]
  I -- push --> R[(Registry)]
  R -- pull --> I
  I -- run --> C[Container]
  C --- V[(Volume)]
  C --- N[Network]
```

| Word | Meaning |
| :-- | :-- |
| **Dockerfile** | The recipe: which base, which files, which command |
| **Image** | The result of the recipe. It never changes, and can be copied to any computer |
| **Container** | One running copy of an image. Files written inside are gone when it is removed |
| **Registry** | A store for images, such as Docker Hub |
| **Volume** | A folder outside the container, for data that must stay |
| **Layer** | One step of the recipe. Unchanged steps are reused, so the next image is ready faster |

## Try it

You need [Docker](https://docs.docker.com/get-started/get-docker/). Port 18090 must be free.

```bash
mkdir -p /tmp/docker-lesson && cd /tmp/docker-lesson
echo '<h1>Hello from my image</h1>' > index.html
cat > Dockerfile <<'DOCKER'
FROM nginx:1.29-alpine
COPY index.html /usr/share/nginx/html/
DOCKER
docker build -t my-page:1.0 .
docker run -d --name my-page -p 127.0.0.1:18090:80 my-page:1.0
sleep 2
curl -f http://localhost:18090
```

```text
<h1>Hello from my image</h1>
```

Change the page and curl again. Nothing changes, because the image is a fixed copy. You need a new image and a new container:

```bash
echo '<h1>Version two</h1>' > index.html
curl -f http://localhost:18090
docker build -q -t my-page:2.0 .
docker rm -f my-page
docker run -d --name my-page -p 127.0.0.1:18090:80 my-page:2.0
sleep 2
curl -f http://localhost:18090 | grep 'Version two'
```

Clean up:

```bash
docker rm -f my-page
docker rmi my-page:1.0 my-page:2.0
```

## Commands for every day

```sh
docker ps -a                       # all containers, also the stopped ones
docker logs -f --tail 50 NAME      # what does it say? follow the last 50 lines
docker exec -it NAME sh            # open a shell inside
docker inspect NAME                # every setting: network, volumes, exit code
docker stats                       # memory and CPU, live
docker system df                   # what uses the disk?
docker system prune                # delete stopped containers and unused data (asks first)
```

More: [the 20 most useful Docker commands](./basics/top-docker-cmd.md)

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| Using the tag `latest` | You cannot say what is running, and cannot go back | Use a version: `my-page:1.4.2` |
| A password in the Dockerfile or in `ENV` | Everybody with the image can read it, also after you "delete" it in a later step | Pass it when the container starts, or use a [secret](https://docs.docker.com/build/building/secrets/) |
| Running as root | A hole in your app gives the attacker more power | `USER 1000` in the Dockerfile |
| Data only inside the container | It is gone after the next update | A volume, and a backup of it |
| `COPY . .` before installing packages | Every small change installs everything again | Copy the package list first, install, then copy the code |
| No `.dockerignore` | `.git`, passwords and test data end up in the image | List what must stay outside |

## Is Docker the right tool?

Yes, for apps that should run the same in many places. One server with a few containers is well served by [Docker Compose](https://docs.docker.com/compose/). When you need several servers, or updates without downtime, look at [Kubernetes](../k8s/README.md).

## Learn more

- **Do it with a real app:** [step 2 of the learning path](../../getting-started/02-docker.md)
- **Exercises with solutions:** [from a web server to a small, safe image](./practice/README.md)
- **Repair something broken:** [connection reset by peer](../../labs/docker-connection-reset/README.md), [exit code 137](../../labs/docker-exit-code-137/README.md)
- **More examples:** [a Python app](./advanced/README.md)
- **Official:** [get started](https://docs.docker.com/get-started/), [good Dockerfiles](https://docs.docker.com/build/building/best-practices/), [all commands](https://docs.docker.com/reference/cli/docker/)
- **Book:** _Docker in Action, Second Edition_ by Jeff Nickoloff and Stephen Kuenzli (Manning)
