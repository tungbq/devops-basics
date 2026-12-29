# Terraform

Terraform creates servers, networks and databases from text files. You see what will change before it changes, and you can create the same setup again.

<!-- tested -->

## In short

Clicking in a cloud portal is quick once. The second environment is a little different, and nobody remembers why. With Terraform you describe the result in files, keep them in Git, and review a change like any other code.

Terraform compares three things: your **code** (what you want), its **state** (what it created before) and the **real world** (what is there now). The **plan** is the list of differences, and `apply` works through that list.

```mermaid
flowchart LR
  C[.tf files] --> P[plan] --> A[apply] --> R[Cloud resources]
  A --> S[(State)] --> P
  Pr[Providers] --> R
  M[Modules] -.- C
```

| Word | Meaning |
| :-- | :-- |
| **Resource** | One thing Terraform manages, such as a server or a DNS record |
| **Provider** | The plugin that talks to AWS, Azure, Cloudflare and hundreds of others |
| **State** | Terraform's memory: which resource in the code is which real thing |
| **Module** | A folder of code that you use several times with different inputs |
| **Drift** | Somebody changed the real thing by hand, so it differs from the code |

[OpenTofu](../opentofu/README.md) is an open source version of the same tool. Almost everything here works with both.

## Try it

You need [Terraform](https://developer.hashicorp.com/terraform/install), and no cloud account. Files on your computer take the place of servers:

```bash
rm -rf /tmp/terraform-lesson && mkdir /tmp/terraform-lesson && cd /tmp/terraform-lesson
cat > main.tf <<'TF'
variable "servers" {
  type    = set(string)
  default = ["web", "db"]
}

resource "local_file" "server" {
  for_each = var.servers
  filename = "${path.module}/${each.key}.txt"
  content  = "I am the ${each.key} server\n"
}
TF
terraform init
terraform plan
```

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

Read that line every time. It is your last chance to stop. Now create them:

```bash
terraform apply -auto-approve
cat web.txt
```

Somebody deletes a "server" by hand. Terraform notices, and brings it back:

```bash
rm db.txt
terraform plan | grep '1 to add'
terraform apply -auto-approve
test -f db.txt
```

Clean up:

```bash
terraform destroy -auto-approve
```

## Commands for every day

```sh
terraform fmt -recursive             # one style for everybody
terraform validate                   # is the code correct?
terraform plan -out=tfplan           # preview, and save exactly this plan
terraform apply tfplan               # do what you have reviewed, nothing else
terraform state list                 # what does Terraform manage?
terraform state show ADDRESS         # all details of one resource
terraform import ADDRESS ID          # take over something that was made by hand
terraform test                       # run the tests of your module
```

More: [Terraform commands with examples](https://cmd.tungbq.dev/#terraform-commands)

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| Not reading `to destroy` in the plan | The database is gone, with its data | Read it, and set `prevent_destroy` on what must stay |
| Renaming a resource in the code | Terraform deletes the old one and creates a new one | A `moved` block, see [this lab](../../labs/terraform-rename-destroys-resource/README.md) |
| State on one laptop, or in Git | Two people change things at the same time. The state can also contain passwords | A [remote backend](https://developer.hashicorp.com/terraform/language/backend) with locking and few readers |
| Everything in one state | Every plan is slow, and one mistake can break everything | Split it: network, database, app |
| No versions for providers | The code that worked yesterday fails today | `required_providers` with a version, and `.terraform.lock.hcl` in Git |
| `count` for a list of things | Remove the first one, and all others move up and are created again | `for_each`, as above |

## Learn more

- **Exercises with solutions:** [read the plan, rename safely, a tested module](./practice/README.md)
- **Repair something broken:** [1 to destroy, after only changing a name](../../labs/terraform-rename-destroys-resource/README.md)
- **More examples:** [basics](./basics/README.md), [advanced](./advanced/README.md), [a sample project](https://github.com/tungbq/terraform-sample-project), [labs on AWS](https://github.com/tungbq/aws-lab-with-terraform)
- **Next tools:** [Ansible](../ansible/README.md) sets up what is inside the servers. [Trivy](../trivy/README.md) finds unsafe settings in your code
- **Official:** [tutorials](https://developer.hashicorp.com/terraform/tutorials), [language](https://developer.hashicorp.com/terraform/language), [style guide](https://developer.hashicorp.com/terraform/language/style)
- **Book:** _Terraform: Up and Running_ by Yevgeniy Brikman (O'Reilly)
