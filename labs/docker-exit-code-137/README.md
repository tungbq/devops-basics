# Docker container stops with exit code 137

Every night a job imports the orders of the day. Since the shop got busy, the job stops halfway. There is no error message in its log.

**Level:** intermediate. **You need:** Docker.

## Start

```bash
./labs/lab.sh start docker-exit-code-137
```

```text
$ docker ps -a --filter name=lab-docker-exit-code-137 --format '{{.Names}}  {{.Status}}'
lab-docker-exit-code-137-import-1  Exited (137) 10 seconds ago

$ docker logs lab-docker-exit-code-137-import-1
Importing orders
```

## Your task

Make the import finish with all 1,000,000 orders. The server has no memory left, so **the limit of 64 MB must stay**. The files are in `labs/.work/docker-exit-code-137/`.

The check starts the import again with your changes.

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check docker-exit-code-137
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Exit codes above 128 mean the process was stopped by a signal: 137 - 128 = 9, which is `SIGKILL`. Who sent it?

```bash
docker inspect lab-docker-exit-code-137-import-1 --format '{{.State.OOMKilled}}'
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

Open `import_orders.py`. How many orders are in memory at the same time?

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

`OOMKilled` is `true`: the container needed more memory than its limit, so the Linux kernel stopped it. It gets no chance to write an error. The script puts all orders into a list before it adds them up, so it needs more memory every time the shop grows.

### Fix

Handle one line at a time. Memory use then stays the same, however many orders there are:

```python
count = total = 0
with open("/tmp/orders.csv") as export:
    for line in export:
        number, price = line.strip().split(",")
        count += 1
        total += int(price)
```

To let the lab apply this fix for you: `./labs/lab.sh solve docker-exit-code-137`

### How to avoid it

- Docker sometimes misses this and shows `OOMKilled: false`. If nobody stopped the container and the exit code is 137, look at memory first
- Raising the limit is right when the work really needs it. Here it only moves the problem to a busier day
- Watch memory use against the limit, and get a warning before it is reached
- In Kubernetes the same problem shows up as `OOMKilled` in `kubectl describe pod`

</details>

## Clean up

```bash
./labs/lab.sh stop docker-exit-code-137
```

Read more: [Docker resource limits](https://docs.docker.com/engine/containers/resource_constraints/) · [Docker topic](../../topics/docker/README.md)
