# SSL certificate problem: unable to get local issuer certificate

The shop has a new certificate. It opens in the browser of the person who installed it, but the mobile app and all scripts refuse to connect.

**Level:** intermediate. **You need:** Docker, curl and openssl.

## Start

```bash
./labs/lab.sh start tls-missing-intermediate
```

Run this in `labs/.work/tls-missing-intermediate/`. The options tell curl to trust the lab's root certificate and where to find `shop.test`:

```text
$ curl --cacert certs/root.crt --resolve shop.test:18105:127.0.0.1 https://shop.test:18105
curl: (60) SSL certificate problem: unable to get local issuer certificate
```

## Your task

Make the same command answer `The shop is open`. Visitors only have `root.crt`, so you cannot change that file, and `curl -k` is not a fix. After a change:

```bash
docker restart lab-tls-missing-intermediate-web-1
```

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check tls-missing-intermediate
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Who signed what? Compare `issuer` and `subject` of the three certificates:

```bash
for name in server intermediate root; do
  openssl x509 -in certs/$name.crt -noout -subject -issuer
done
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

Count the certificates that the server sends:

```bash
openssl s_client -connect localhost:18105 -servername shop.test -showcerts </dev/null 2>/dev/null | grep -c BEGIN
```

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

The certificate of the shop is signed by an intermediate certificate, and that one is signed by the root. Clients only know the root. The server sends its own certificate and leaves out the intermediate, so clients cannot connect the two.

Some browsers remember intermediates from other sites or download them. That is why it worked for one person.

### Fix

Send both certificates, the shop's own one first:

```bash
cat certs/server.crt certs/intermediate.crt > certs/fullchain.crt
```

In `nginx.conf`:

```nginx
ssl_certificate /certs/fullchain.crt;
```

To let the lab apply this fix for you: `./labs/lab.sh solve tls-missing-intermediate`

### How to avoid it

- With Let's Encrypt, use `fullchain.pem`, not `cert.pem`
- Test with `curl` or `openssl s_client`, not with a browser
- Never solve this with `curl -k` or `verify=False`. That accepts every certificate, also a false one

</details>

## Clean up

```bash
./labs/lab.sh stop tls-missing-intermediate
```

Read more: [Nginx certificate chains](https://nginx.org/en/docs/http/configuring_https_servers.html#chains) · [Nginx topic](../../topics/nginx/README.md)
