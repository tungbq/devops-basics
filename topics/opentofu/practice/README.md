# OpenTofu practice

OpenTofu variables, loops, safe changes, modules and tests, all with local resources. No cloud account needed.

**You need:** Docker. OpenTofu runs from its official image.

```bash
mkdir -p /tmp/tofu-practice && cd /tmp/tofu-practice
tofu() { docker run --rm -i -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/work" -w /work ghcr.io/opentofu/opentofu:latest "$@"; }
```

## Exercise 1: First apply (beginner)

Create a file `out/hello.txt` with OpenTofu.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > main.tf <<'TF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "hello" {
  filename = "${path.module}/out/hello.txt"
  content  = "hello\n"
}
TF
tofu init -input=false
tofu apply -auto-approve -input=false
```

</details>

**Check:** a second plan finds nothing to change.

```bash
grep -qx hello out/hello.txt
tofu plan -detailed-exitcode -input=false
```

## Exercise 2: Variables, loops and outputs (beginner)

Create one config file per service in the list `["api", "web"]`, and output the file names.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > services.tf <<'TF'
variable "services" {
  type    = set(string)
  default = ["api", "web"]
}

resource "local_file" "service" {
  for_each = var.services
  filename = "${path.module}/out/${each.key}.conf"
  content  = "service = ${each.key}\n"
}

output "files" {
  value = [for f in local_file.service : f.filename]
}
TF
tofu apply -auto-approve -input=false
```

</details>

**Check:**

```bash
test -f out/api.conf && test -f out/web.conf
tofu output -json files | grep 'web.conf'
```

## Exercise 3: Read the plan before you change (intermediate)

Add a `worker` service. Save the plan, confirm it only adds, then apply exactly that plan.

<details markdown="1">
<summary>Solution</summary>

```bash
tofu plan -input=false -out=tfplan -var 'services=["api","web","worker"]' | tee plan.txt
grep -q '1 to add, 0 to change, 0 to destroy' plan.txt
tofu apply -input=false tfplan
```

</details>

**Check:**

```bash
tofu state list | grep 'local_file.service\["worker"\]'
```

## Exercise 4: Rename without destroying (intermediate)

Rename the resource `hello` to `greeting`. The plan must not destroy anything.

<details markdown="1">
<summary>Solution</summary>

A `moved` block records the rename in code, so teammates get it too.

```bash
sed -i 's/resource "local_file" "hello"/resource "local_file" "greeting"/' main.tf
cat >> main.tf <<'TF'

moved {
  from = local_file.hello
  to   = local_file.greeting
}
TF
tofu apply -auto-approve -input=false -var 'services=["api","web","worker"]' | tee apply.txt
```

</details>

**Check:**

```bash
grep -q '0 added, 0 changed, 0 destroyed' apply.txt
tofu state list | grep '^local_file.greeting$'
```

## Exercise 5: A tested module (advanced)

Write a module that rejects names with spaces, and test both the good and the bad case.

<details markdown="1">
<summary>Solution</summary>

```bash
mkdir -p module/tests
cat > module/main.tf <<'TF'
variable "name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "Use lowercase letters, digits and dashes."
  }
}

output "bucket_name" {
  value = "team-${var.name}"
}
TF
cat > module/tests/name.tftest.hcl <<'TF'
run "good_name" {
  command = plan
  variables {
    name = "logs"
  }
  assert {
    condition     = output.bucket_name == "team-logs"
    error_message = "unexpected bucket name"
  }
}

run "bad_name" {
  command = plan
  variables {
    name = "My Logs"
  }
  expect_failures = [var.name]
}
TF
cd module
tofu init -input=false
tofu test | tee ../test.txt
cd ..
```

</details>

**Check:**

```bash
grep -q '2 passed, 0 failed' test.txt
```

## Bonus: Encrypt the state (OpenTofu only)

<details markdown="1">
<summary>Solution</summary>

Start from a fresh folder. Use a real secret manager for the passphrase outside practice.

```bash
mkdir encrypted && cd encrypted
cat > main.tf <<'TF'
terraform {
  encryption {
    key_provider "pbkdf2" "key" {
      passphrase = "practice-only-passphrase"
    }
    method "aes_gcm" "m" {
      keys = key_provider.pbkdf2.key
    }
    state {
      method = method.aes_gcm.m
    }
  }
}

resource "terraform_data" "secret" {
  input = "do-not-read-me"
}
TF
tofu init -input=false
tofu apply -auto-approve -input=false
cd ..
```

</details>

**Check:** the value is not readable in the state file.

```bash
! grep -q do-not-read-me encrypted/terraform.tfstate
```

## Clean up

```bash
tofu destroy -auto-approve -input=false
cd /tmp && rm -rf /tmp/tofu-practice
```

## Go further

- [Migrate from Terraform](https://opentofu.org/docs/intro/migration/)
- [State encryption](https://opentofu.org/docs/language/state/encryption/)
- [`tofu test`](https://opentofu.org/docs/cli/commands/test/)
- [Workspaces](https://opentofu.org/docs/language/state/workspaces/)
