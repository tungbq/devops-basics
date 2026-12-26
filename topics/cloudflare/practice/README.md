# Cloudflare practice

Write Workers and run them on your machine with [Wrangler](https://developers.cloudflare.com/workers/wrangler/). No account is needed for local mode.

**You need:** Node.js 22 or newer and `curl`. Port 18787 must be free.

```bash
mkdir -p /tmp/cf-practice/src && cd /tmp/cf-practice
npm init -y >/dev/null
npm install wrangler@4 >/dev/null 2>&1
cat > wrangler.toml <<'TOML'
name = "practice"
main = "src/index.js"
compatibility_date = "2026-01-01"
TOML
echo 'export default { fetch() { return new Response("start"); } };' > src/index.js
export WRANGLER_SEND_METRICS=false CI=true
./node_modules/.bin/wrangler dev --port 18787 > wrangler.log 2>&1 &
SERVER=$!
url=http://localhost:18787
until curl -fsS "$url" >/dev/null 2>&1; do sleep 2; done
```

`wrangler dev` reloads when a file changes, so the snippets wait a few seconds after each edit.

## Exercise 1: Respond at the edge (beginner)

Return `hello` followed by the `name` query parameter.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > src/index.js <<'JS'
export default {
  fetch(request) {
    const name = new URL(request.url).searchParams.get("name") ?? "world";
    return new Response(`hello ${name}\n`);
  },
};
JS
sleep 4
```

</details>

**Check:**

```bash
curl -fsS "$url/?name=edge" | grep -x 'hello edge'
```

## Exercise 2: Redirect (beginner)

Send `/old` to `/new` with a permanent redirect.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > src/index.js <<'JS'
export default {
  fetch(request) {
    const url = new URL(request.url);
    if (url.pathname === "/old") return Response.redirect(new URL("/new", url), 301);
    return new Response(`path ${url.pathname}\n`);
  },
};
JS
sleep 4
```

</details>

**Check:**

```bash
curl -sS -D - -o /dev/null "$url/old" | grep -E '^HTTP/1.1 301'
```

## Exercise 3: Security headers (intermediate)

Add `X-Content-Type-Options` and `Strict-Transport-Security` to every response.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > src/index.js <<'JS'
export default {
  fetch() {
    const response = new Response("secure\n");
    response.headers.set("X-Content-Type-Options", "nosniff");
    response.headers.set("Strict-Transport-Security", "max-age=31536000");
    return response;
  },
};
JS
sleep 4
```

</details>

**Check:**

```bash
curl -sS -D headers -o /dev/null "$url"
grep -i 'x-content-type-options: nosniff' headers && grep -i 'strict-transport-security' headers
```

## Exercise 4: Count with KV (intermediate)

Count the visits in a Workers KV namespace.

<details markdown="1">
<summary>Solution</summary>

```bash
cat >> wrangler.toml <<'TOML'

[[kv_namespaces]]
binding = "COUNTERS"
id = "local-only"
TOML
cat > src/index.js <<'JS'
export default {
  async fetch(request, env) {
    const visits = Number((await env.COUNTERS.get("visits")) ?? 0) + 1;
    await env.COUNTERS.put("visits", String(visits));
    return new Response(`${visits}\n`);
  },
};
JS
sleep 6
```

</details>

**Check:** the number goes up.

```bash
first=$(curl -fsS "$url"); second=$(curl -fsS "$url")
test "$second" -gt "$first"
```

KV is eventually consistent in production, so use Durable Objects when a count must be exact.

## Exercise 5: Protect a route (advanced)

`/admin` needs the header `Authorization: Bearer <token>`, with the token passed in as a variable.

<details markdown="1">
<summary>Solution</summary>

A plain variable is fine locally. For real deployments, store the token with `wrangler secret put`.

```bash
cat >> wrangler.toml <<'TOML'

[vars]
ADMIN_TOKEN = "practice-only"
TOML
cat > src/index.js <<'JS'
export default {
  fetch(request, env) {
    if (new URL(request.url).pathname !== "/admin") return new Response("public\n");
    const allowed = request.headers.get("Authorization") === `Bearer ${env.ADMIN_TOKEN}`;
    return new Response(allowed ? "admin\n" : "denied\n", { status: allowed ? 200 : 401 });
  },
};
JS
sleep 6
```

</details>

**Check:**

```bash
test "$(curl -s -o /dev/null -w '%{http_code}' "$url/admin")" = 401
curl -fsS -H 'Authorization: Bearer practice-only' "$url/admin" | grep -x admin
```

## Clean up

```bash
kill "$SERVER"; wait "$SERVER" 2>/dev/null || true
cd /tmp && rm -rf /tmp/cf-practice
```

## Go further

- [Workers documentation](https://developers.cloudflare.com/workers/)
