# Vault practice

Store, version, restrict and encrypt secrets using a local dev server.

**You need:** Docker. Dev mode keeps everything in memory and is never for production.

```bash
docker network create vault-practice
docker run -d --name practice-vault --network vault-practice --cap-add IPC_LOCK \
  -e VAULT_DEV_ROOT_TOKEN_ID=practice-root -e VAULT_ADDR=http://127.0.0.1:8200 hashicorp/vault:1.20
vault() { docker exec -i -e VAULT_TOKEN="${VAULT_TOKEN:-practice-root}" practice-vault vault "$@"; }
until vault status >/dev/null 2>&1; do sleep 1; done
```

## Exercise 1: Versioned key-value secrets (beginner)

Store a database password, change it, and read the old version back.

<details markdown="1">
<summary>Solution</summary>

```bash
vault kv put secret/myapp/db user=app password=first-practice-value
vault kv patch secret/myapp/db password=second-practice-value
```

</details>

**Check:**

```bash
test "$(vault kv get -field=password secret/myapp/db)" = second-practice-value
test "$(vault kv get -version=1 -field=password secret/myapp/db)" = first-practice-value
```

## Exercise 2: Least privilege with a policy (intermediate)

Create a token that can read `myapp` secrets and nothing else.

<details markdown="1">
<summary>Solution</summary>

KV version 2 policies use `secret/data/...` paths.

```bash
vault policy write myapp-read - <<'HCL'
path "secret/data/myapp/*" {
  capabilities = ["read"]
}
HCL
vault kv put secret/other/db password=not-yours
app_token=$(vault token create -policy=myapp-read -ttl=30m -field=token)
```

</details>

**Check:**

```bash
VAULT_TOKEN=$app_token vault kv get secret/myapp/db >/dev/null
! VAULT_TOKEN=$app_token vault kv get secret/other/db 2>/dev/null
! VAULT_TOKEN=$app_token vault kv put secret/myapp/db password=x 2>/dev/null
```

## Exercise 3: Log in as an application with AppRole (intermediate)

Let a program get its own short-lived token from a role ID and a secret ID.

<details markdown="1">
<summary>Solution</summary>

```bash
vault auth enable approle
vault write auth/approle/role/myapp token_policies=myapp-read token_ttl=20m secret_id_num_uses=1
role_id=$(vault read -field=role_id auth/approle/role/myapp/role-id)
secret_id=$(vault write -f -field=secret_id auth/approle/role/myapp/secret-id)
token=$(vault write -field=token auth/approle/login role_id="$role_id" secret_id="$secret_id")
```

</details>

**Check:** the token works, and the secret ID cannot be used twice.

```bash
VAULT_TOKEN=$token vault kv get secret/myapp/db >/dev/null
! vault write auth/approle/login role_id="$role_id" secret_id="$secret_id" 2>/dev/null
```

## Exercise 4: Encryption as a service (intermediate)

Encrypt a value without the application ever holding the key, then rotate the key.

<details markdown="1">
<summary>Solution</summary>

```bash
vault secrets enable transit
vault write -f transit/keys/orders
cipher=$(vault write -field=ciphertext transit/encrypt/orders plaintext="$(printf 'card-1234' | base64)")
vault write -f transit/keys/orders/rotate
```

</details>

**Check:** old ciphertext still decrypts after rotation.

```bash
test "$(vault write -field=plaintext transit/decrypt/orders ciphertext="$cipher" | base64 -d)" = card-1234
```

## Exercise 5: Dynamic database credentials (advanced)

Have Vault create a PostgreSQL user on demand and delete it on revoke.

<details markdown="1">
<summary>Solution</summary>

```bash
docker run -d --name practice-db --network vault-practice -e POSTGRES_PASSWORD=practice-only postgres:16-alpine
until docker exec practice-db pg_isready -h 127.0.0.1 -U postgres >/dev/null; do sleep 1; done
vault secrets enable database
vault write database/config/app plugin_name=postgresql-database-plugin allowed_roles=reader \
  connection_url='postgresql://{{username}}:{{password}}@practice-db:5432/postgres?sslmode=disable' \
  username=postgres password=practice-only
vault write database/roles/reader db_name=app default_ttl=10m max_ttl=1h \
  creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}';"
lease=$(vault read -field=lease_id database/creds/reader)
users() { docker exec practice-db psql -U postgres -tAc "SELECT count(*) FROM pg_roles WHERE rolname LIKE 'v-%'"; }
test "$(users)" = 1
vault lease revoke "$lease"
sleep 2
```

</details>

**Check:** the user is gone.

```bash
test "$(users)" = 0
```

## Clean up

```bash
docker rm -f -v practice-vault practice-db
docker network rm vault-practice
```

## Go further

- [KV version 2](https://developer.hashicorp.com/vault/docs/secrets/kv/kv-v2)
- [AppRole](https://developer.hashicorp.com/vault/docs/auth/approle)
- [Transit](https://developer.hashicorp.com/vault/docs/secrets/transit)
- [PostgreSQL secrets engine](https://developer.hashicorp.com/vault/docs/secrets/databases/postgresql)
- [Vault Agent Injector on Kubernetes](https://developer.hashicorp.com/vault/docs/platform/k8s/injector)
