# Snyk basics: find and fix your first vulnerabilities

Scan a dependency, a Terraform file and a container image. You need a free [Snyk account](https://snyk.io/login), Node.js and Docker.

```bash
npm install -g snyk
snyk auth
```

The samples below are deliberately insecure. Create them outside any real project.

## 1. Dependencies

```bash
mkdir -p /tmp/snyk-lab/app && cd /tmp/snyk-lab/app
npm init -y
npm install lodash@4.17.15   # an old version with known vulnerabilities

snyk test
```

Each finding shows the severity, the path that pulls the package in and the version that fixes it. Upgrade and scan again:

```bash
npm install lodash@latest
snyk test
```

## 2. Infrastructure as code

```bash
mkdir -p /tmp/snyk-lab/iac && cd /tmp/snyk-lab/iac
cat > main.tf <<'TF'
resource "aws_security_group" "open_ssh" {
  name = "open-ssh"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
TF

snyk iac test main.tf
```

The finding is SSH open to the whole internet. Restrict `cidr_blocks` to your own range and scan again.

## 3. Container image

```bash
snyk container test node:18-alpine --severity-threshold=high
```

Old base images carry known vulnerabilities. Compare with a current tag.

## 4. Fail a pipeline only on what matters

```bash
snyk test --severity-threshold=high
```

The command exits with a non-zero code when it finds something at that level, which fails a CI step. In CI, pass the token in the `SNYK_TOKEN` environment variable from your secret store.

## 5. Accept a risk, for a limited time

```bash
snyk ignore --id=<issue-id> --expiry=2026-12-31 --reason="not reachable in our code"
```

This writes a `.snyk` file. Commit it, so the decision is reviewed like code, and set an expiry date that is still ahead.

## Monitor over time

`snyk monitor` saves a snapshot to your account and alerts you when new vulnerabilities affect it.
