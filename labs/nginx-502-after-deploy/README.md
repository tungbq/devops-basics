# Nginx returns 502 Bad Gateway after every deployment

Nginx passes requests to the shop. Each time the team releases a new version, visitors see 502 until somebody restarts Nginx. The new version itself runs fine.

**Level:** intermediate. **You need:** Docker and curl.

## Start

```bash
./labs/lab.sh start nginx-502-after-deploy
```

```text
$ curl -i http://localhost:18104
HTTP/1.1 502 Bad Gateway

$ docker logs --tail 2 lab-nginx-502-after-deploy-web-1
[error] connect() failed (113: Host is unreachable) while connecting to upstream, ...
upstream: "http://10.203.104.21:3000/"
```

The first requests after a release can also show `504 Gateway Time-out`.

## Your task

Change `nginx.conf` so a release needs no restart of Nginx. The files are in `labs/.work/nginx-502-after-deploy/`. Load your change with:

```bash
docker restart lab-nginx-502-after-deploy-web-1
```

The check releases one more version with `deploy.sh`, then waits up to 20 seconds for it.

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check nginx-502-after-deploy
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Compare the address in the error with the real address of the app:

```bash
docker exec lab-nginx-502-after-deploy-web-1 getent hosts app
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

Nginx looks up a name in `proxy_pass` once, when it starts. It looks it up again only if the address is in a **variable** and it knows which DNS server to ask (`resolver`). Docker's DNS server is `127.0.0.11`.

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

A new container gets a new address. Nginx asked for the address of `app` when it started, and keeps using it. After a release it talks to an address where nothing runs. A restart helps until the next release.

### Fix

Tell Nginx which DNS server to use, and put the name in a variable:

```nginx
server {
  listen 80;
  resolver 127.0.0.11 valid=5s;

  location / {
    set $app http://app:3000;
    proxy_pass $app;
  }
}
```

Nginx now looks the name up again every 5 seconds.

To let the lab apply this fix for you: `./labs/lab.sh solve nginx-502-after-deploy`

### How to avoid it

- In Nginx 1.27.3 and newer, `server app:3000 resolve;` inside an `upstream` block with a `zone` does the same
- In Kubernetes, point Nginx at a Service. Its address stays the same when Pods change
- Test a release through the proxy, not only the new container

</details>

## Clean up

```bash
./labs/lab.sh stop nginx-502-after-deploy
```

Read more: [Nginx resolver](https://nginx.org/en/docs/http/ngx_http_core_module.html#resolver) · [Nginx topic](../../topics/nginx/README.md)
