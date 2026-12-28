# Terraform wants to destroy and recreate a renamed resource

A colleague gave the database a better name in the code: `db` became `orders`. Nothing else changed. You run `plan` before the release, and it is about to delete all customer orders.

**Level:** beginner. **You need:** Docker.

## Start

```bash
./labs/lab.sh start terraform-rename-destroys-resource
```

Run this in `labs/.work/terraform-rename-destroys-resource/`. The script runs Terraform in a container:

```text
$ ./terraform.sh plan
  # terraform_data.db will be destroyed
  # (because terraform_data.db is not in configuration)
  # terraform_data.orders will be created

Plan: 1 to add, 0 to change, 1 to destroy.
```

The database is a stand-in (`terraform_data`), so you need no cloud account.

## Your task

Give the database its new name in Terraform **without destroying it**, and apply the change. **Do not run `apply` before the plan shows `0 to destroy`.**

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check terraform-rename-destroys-resource
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Terraform does not see a rename. What does it use to connect a block in your code with a real resource?

```bash
./terraform.sh state list
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

Terraform has a block that says "this resource moved from one address to another".

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

Terraform knows a resource by its address, here `terraform_data.db`. When the address is gone from the code, it plans to destroy that resource. The new address is unknown, so it plans to create one.

### Fix

Say that it moved. Add this to `main.tf`:

```hcl
moved {
  from = terraform_data.db
  to   = terraform_data.orders
}
```

Now the plan shows `0 to add, 0 to change, 0 to destroy`. Then apply it:

```bash
./terraform.sh apply
```

To let the lab apply this fix for you: `./labs/lab.sh solve terraform-rename-destroys-resource`

### How to avoid it

- `terraform state mv` does the same by hand, but only for one state. A `moved` block is reviewed with the code and works in every environment
- Protect databases with `prevent_destroy` in Terraform and with a delete lock or deletion protection in the cloud
- Let your pipeline stop when a plan contains `destroy`, until a person approves it

</details>

## Clean up

```bash
./labs/lab.sh stop terraform-rename-destroys-resource
```

Read more: [Refactoring with moved blocks](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring) · [Terraform topic](../../topics/terraform/README.md)
