# Trivy practice

Find vulnerabilities, misconfigurations and secrets, then fix them and gate a build.

**You need:** Docker and internet access. Trivy runs from its official image; findings change as new CVEs are published.

```bash
mkdir -p /tmp/trivy-practice && cd /tmp/trivy-practice
trivy() { docker run --rm -i -v "$PWD:/work" -w /work -v trivy-practice-cache:/root/.cache aquasec/trivy:0.70.0 "$@"; }
```

## Exercise 1: Compare two base images (beginner)

Count the serious vulnerabilities in an old image and a current one.

<details markdown="1">
<summary>Solution</summary>

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL python:3.9 > old.txt
trivy image --scanners vuln --severity HIGH,CRITICAL python:3.13-alpine > new.txt
grep 'Total:' old.txt new.txt || true
```

</details>

**Check:** both reports exist. Smaller, newer images usually have far fewer findings.

```bash
test -s old.txt && test -s new.txt
```

## Exercise 2: Fix a misconfigured Dockerfile (beginner)

Scan this Dockerfile and fix what Trivy reports until it passes.

```bash
mkdir -p app
printf 'FROM alpine:latest\nCMD ["sleep", "60"]\n' > app/Dockerfile
```

<details markdown="1">
<summary>Solution</summary>

Pin the tag, run as a normal user and declare a health check.

```bash
trivy config app || true
cat > app/Dockerfile <<'DOCKER'
FROM alpine:3.22
RUN adduser -D app
USER app
HEALTHCHECK CMD ["true"]
CMD ["sleep", "60"]
DOCKER
```

</details>

**Check:** `--exit-code 1` fails the command if anything is found.

```bash
trivy config --exit-code 1 app
```

## Exercise 3: Catch a committed secret (intermediate)

Scan a folder that contains a private key, then remove the problem.

<details markdown="1">
<summary>Solution</summary>

A real leaked key must also be revoked: deleting the file does not remove it from Git history.

```bash
mkdir -p leak
docker run --rm alpine:3.22 sh -c 'apk add -q openssl && openssl genrsa 2048 2>/dev/null' > leak/id_rsa
trivy fs --scanners secret --exit-code 1 leak > secret.txt || true
grep -i 'private' secret.txt
rm leak/id_rsa
```

</details>

**Check:**

```bash
trivy fs --scanners secret --exit-code 1 leak
```

## Exercise 4: Produce and scan an SBOM (intermediate)

Create a CycloneDX list of everything in an image, then scan the list instead of the image.

<details markdown="1">
<summary>Solution</summary>

```bash
trivy image --format cyclonedx --output sbom.json alpine:3.22
trivy sbom --severity HIGH,CRITICAL sbom.json
```

</details>

**Check:**

```bash
grep '"bomFormat": "CycloneDX"' sbom.json
```

## Exercise 5: Write a build gate (advanced)

Fail on fixable critical findings, while allowing one reviewed exception with a written reason.

<details markdown="1">
<summary>Solution</summary>

`.trivyignore` holds accepted findings. Record why, and when to look again. The ID below is only an example.

```bash
cat > .trivyignore <<'IGNORE'
# Reason: affected feature is not used. Review by: 2027-03-01
CVE-2000-0000
IGNORE
gate() {
  trivy image --scanners vuln --severity CRITICAL --ignore-unfixed \
    --ignorefile .trivyignore --exit-code 1 "$1"
}
gate alpine:3.22 || echo "gate failed: new critical findings"
```

</details>

**Check:** the old image must not pass.

```bash
! gate python:3.9-bullseye >/dev/null
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/trivy-practice
docker volume rm trivy-practice-cache
```

## Go further

- [Trivy in GitHub Actions](https://github.com/aquasecurity/trivy-action)
- [Scan a Kubernetes cluster](https://trivy.dev/latest/docs/target/kubernetes/)
