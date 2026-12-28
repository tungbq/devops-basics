# Terraform practice

Variables, loops, safe changes, modules and tests, all with local resources. No cloud account needed.

**You need:** Docker. Terraform runs from its official image.

```bash
mkdir -p /tmp/terraform-practice && cd /tmp/terraform-practice
terraform() { docker run --rm -i -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/work" -w /work hashicorp/terraform:1.17 "$@"; }
```

## Exercise 1: First apply (beginner)

Create a file `out/hello.txt` with Terraform.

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
terraform init -input=false
terraform apply -auto-approve -input=false
```

</details>

**Check:** a second plan finds nothing to change.

```bash
grep -qx hello out/hello.txt
terraform plan -detailed-exitcode -input=false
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
terraform apply -auto-approve -input=false
```

</details>

**Check:**

```bash
test -f out/api.conf && test -f out/web.conf
terraform output -json files | grep 'web.conf'
```

## Exercise 3: Read the plan before you change (intermediate)

Add a `worker` service. Save the plan, confirm it only adds, then apply exactly that plan.

<details markdown="1">
<summary>Solution</summary>

```bash
terraform plan -input=false -out=tfplan -var 'services=["api","web","worker"]' | tee plan.txt
grep -q '1 to add, 0 to change, 0 to destroy' plan.txt
terraform apply -input=false tfplan
```

</details>

**Check:**

```bash
terraform state list | grep 'local_file.service\["worker"\]'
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
terraform apply -auto-approve -input=false -var 'services=["api","web","worker"]' | tee apply.txt
```

</details>

**Check:**

```bash
grep -q '0 added, 0 changed, 0 destroyed' apply.txt
terraform state list | grep '^local_file.greeting$'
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
terraform init -input=false
terraform test | tee ../test.txt
cd ..
```

</details>

**Check:**

```bash
grep -q '2 passed, 0 failed' test.txt
```

## Clean up

```bash
terraform destroy -auto-approve -input=false
cd /tmp && rm -rf /tmp/terraform-practice
```

## Go further

- [Get started on Azure](https://developer.hashicorp.com/terraform/tutorials/azure-get-started)
- [App Service with Terraform](https://learn.microsoft.com/en-us/azure/app-service/provision-resource-terraform?tabs=linux)
- [Deploy AKS with Terraform](https://learn.microsoft.com/en-us/azure/aks/learn/quick-kubernetes-deploy-terraform?pivots=development-environment-azure-cli)

## Next: repair something broken

Try the break-and-fix labs: [a rename that destroys a database](../../../labs/terraform-rename-destroys-resource/README.md).
