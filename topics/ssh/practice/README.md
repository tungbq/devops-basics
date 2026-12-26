# SSH practice

Practise keys, config, file copy, tunnels and jump hosts against two local containers. No real server needed.

**You need:** Docker, an OpenSSH client and `curl`. Ports 12222 and 18082 must be free.

```bash
mkdir -p /tmp/ssh-practice && cd /tmp/ssh-practice
cat > Dockerfile <<'DOCKER'
FROM alpine:3
RUN apk add --no-cache openssh python3 && ssh-keygen -A && adduser -D dev && echo 'dev:*' | chpasswd -e \
 && sed -i 's/^AllowTcpForwarding no/AllowTcpForwarding yes/' /etc/ssh/sshd_config
CMD ["/usr/sbin/sshd", "-D", "-e"]
DOCKER
docker build -q -t ssh-practice .
docker network create ssh-practice
docker run -d --name bastion --network ssh-practice -p 127.0.0.1:12222:22 ssh-practice
docker run -d --name private-host --network ssh-practice ssh-practice
```

`bastion` is reachable from your machine. `private-host` is only reachable from `bastion`.

## Exercise 1: Log in with a key (beginner)

Create an Ed25519 key and log in to `bastion` as `dev` with it.

<details markdown="1">
<summary>Solution</summary>

On a real server you would use `ssh-copy-id`. Here there is no password login, so install the public key through Docker.

```bash
ssh-keygen -q -t ed25519 -N '' -f id_practice   # use a passphrase for real keys
for host in bastion private-host; do
  docker exec "$host" mkdir -p -m 700 /home/dev/.ssh
  docker cp id_practice.pub "$host:/home/dev/.ssh/authorized_keys"
  docker exec "$host" chown -R dev:dev /home/dev/.ssh
done
sleep 1
ssh -i id_practice -p 12222 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile="$PWD/known_hosts" dev@127.0.0.1 true
```

</details>

**Check:**

```bash
ssh-keygen -F '[127.0.0.1]:12222' -f known_hosts >/dev/null   # works even when host names are hashed
```

## Exercise 2: Write an SSH config (beginner)

Make `ssh -F config bastion` work without any other options.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > config <<CONF
Host bastion
    HostName 127.0.0.1
    Port 12222

Host private-host
    ProxyJump bastion

Host *
    User dev
    IdentityFile $PWD/id_practice
    IdentitiesOnly yes
    UserKnownHostsFile $PWD/known_hosts
    StrictHostKeyChecking accept-new
CONF
```

</details>

**Check:**

```bash
test "$(ssh -F config bastion whoami)" = dev
```

## Exercise 3: Reach a private host (intermediate)

Run `hostname` on `private-host` from your machine, without copying your private key anywhere.

<details markdown="1">
<summary>Solution</summary>

`ProxyJump` in the config above does it. Without a config file the flag is `ssh -J`.

```bash
ssh -F config private-host hostname > name.txt
```

</details>

**Check:**

```bash
test "$(cat name.txt)" = "$(docker inspect private-host --format '{{.Config.Hostname}}')"
```

## Exercise 4: Copy files through the jump host (intermediate)

Send a file to `private-host` and read it back.

<details markdown="1">
<summary>Solution</summary>

```bash
echo "release notes" > notes.txt
scp -q -F config notes.txt private-host:/tmp/notes.txt
scp -q -F config private-host:/tmp/notes.txt copy.txt
```

</details>

**Check:**

```bash
cmp notes.txt copy.txt
```

## Exercise 5: Tunnel to a private web service (advanced)

Start a web server that listens only on `private-host`'s own loopback, then open it at `http://localhost:18082`.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec -d private-host python3 -m http.server 8000 --bind 127.0.0.1 --directory /tmp
sleep 1
ssh -F config -f -N -M -S tunnel.sock -L 18082:127.0.0.1:8000 private-host
```

</details>

**Check:**

```bash
sleep 1
curl -fsS http://localhost:18082/notes.txt | grep -q "release notes"
```

## Clean up

```bash
ssh -F config -S tunnel.sock -O exit private-host
docker rm -f bastion private-host
docker network rm ssh-practice
docker rmi ssh-practice
cd /tmp && rm -rf /tmp/ssh-practice
```

## Go further

- [OpenSSH manual](https://man.openbsd.org/ssh)
- [ssh_config reference](https://man.openbsd.org/ssh_config)
