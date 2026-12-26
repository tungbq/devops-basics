# Packer practice

Make repeatable machine images. The Docker builder lets you learn everything without a cloud account.

**You need:** [Packer](https://developer.hashicorp.com/packer/install) and Docker.

```bash
mkdir -p /tmp/packer-practice && cd /tmp/packer-practice
```

## Exercise 1: Your first image (beginner)

Start from Alpine and save the result as `practice/base:1`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > image.pkr.hcl <<'HCL'
packer {
  required_plugins {
    docker = {
      source  = "github.com/hashicorp/docker"
      version = "~> 1.1"
    }
  }
}

source "docker" "base" {
  image  = "alpine:3.22"
  commit = true
}

build {
  sources = ["source.docker.base"]

  post-processor "docker-tag" {
    repository = "practice/base"
    tags       = ["1"]
  }
}
HCL
packer init .
packer build .
```

</details>

**Check:**

```bash
docker image inspect practice/base:1 >/dev/null
```

## Exercise 2: Provision it (beginner)

Install `curl` into the image with a shell provisioner.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's/  sources = \["source.docker.base"\]/&\n\n  provisioner "shell" {\n    inline = ["apk add --no-cache curl"]\n  }/' image.pkr.hcl
packer build .
```

</details>

**Check:**

```bash
docker run --rm practice/base:1 curl --version >/dev/null
```

## Exercise 3: Variables (intermediate)

Make the version tag a variable, and build version `2` without editing the file.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > variables.pkr.hcl <<'HCL'
variable "version" {
  type    = string
  default = "1"
}
HCL
sed -i 's/    tags       = \["1"\]/    tags       = [var.version]/' image.pkr.hcl
packer fmt .
packer validate .
packer build -var version=2 .
```

</details>

**Check:**

```bash
docker image inspect practice/base:2 >/dev/null
```

## Exercise 4: Add files and settings (intermediate)

Copy a config file into the image, and make the image run as an ordinary user.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'mode = production' > app.conf
sed -i 's/  commit = true/&\n  changes = ["USER nobody"]/' image.pkr.hcl
sed -i 's/  provisioner "shell" {/  provisioner "file" {\n    source      = "app.conf"\n    destination = "\/etc\/app.conf"\n  }\n\n&/' image.pkr.hcl
packer build -var version=3 .
```

</details>

**Check:**

```bash
docker run --rm practice/base:3 cat /etc/app.conf | grep production
test "$(docker image inspect practice/base:3 --format '{{.Config.User}}')" = nobody
```

## Exercise 5: Test before you publish (advanced)

Make the build fail when the image does not meet your requirements.

<details markdown="1">
<summary>Solution</summary>

A final provisioner that returns a non-zero code stops the build, so no image is tagged.

```bash
cat > verify.sh <<'SH'
#!/bin/sh
set -eu
command -v curl
test -f /etc/app.conf
test -z "${REQUIRE_GIT:-}" || command -v git
SH
cat > checks.pkr.hcl <<'HCL'
variable "require_git" {
  type    = string
  default = ""
}
HCL
python3 - <<'PY'
text = open("image.pkr.hcl").read()
step = '  provisioner "shell" {\n    environment_vars = ["REQUIRE_GIT=${var.require_git}"]\n    script           = "verify.sh"\n  }\n\n  post-processor'
open("image.pkr.hcl", "w").write(text.replace("  post-processor", step, 1))
PY
packer build -var version=4 .
packer build -var version=5 -var require_git=yes . || echo "rejected as expected"
```

</details>

**Check:**

```bash
docker image inspect practice/base:4 >/dev/null
! docker image inspect practice/base:5 >/dev/null 2>&1
```

## Clean up

```bash
docker rmi $(docker images -q practice/base) 2>/dev/null || true
cd /tmp && rm -rf /tmp/packer-practice
```

## Go further

- An AWS template in this repo: [basics/](../basics/)
- [Packer documentation](https://developer.hashicorp.com/packer/docs)
