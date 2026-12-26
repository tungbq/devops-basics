# Snyk practice

Scan dependencies, code, images and infrastructure files.

> **Not verified:** these steps need a Snyk account, so our tests have not run them. If something has changed, please open an issue.

**You need:** a free [Snyk account](https://snyk.io/), the [Snyk CLI](https://docs.snyk.io/snyk-cli/install-or-update-the-snyk-cli), Docker and Node.js. Run `snyk auth` once.

```bash
mkdir -p /tmp/snyk-practice && cd /tmp/snyk-practice
npm init -y >/dev/null && npm install lodash@4.17.15
```

## Exercise 1: Scan dependencies (beginner)

Find the known vulnerabilities in the project.

<details markdown="1">
<summary>Solution</summary>

```bash
snyk test
```

</details>

**Check:** the command reports `lodash` issues and exits with a non-zero code.

## Exercise 2: Fix them (beginner)

<details markdown="1">
<summary>Solution</summary>

```bash
npm install lodash@latest
snyk test
```

</details>

**Check:** the `lodash` findings you saw before are gone.

## Exercise 3: Gate on severity (intermediate)

Fail only on high and critical issues.

<details markdown="1">
<summary>Solution</summary>

```bash
snyk test --severity-threshold=high
```

</details>

**Check:** `echo $?` prints `0` when only lower severities remain.

## Exercise 4: Scan an image and infrastructure (intermediate)

<details markdown="1">
<summary>Solution</summary>

```bash
snyk container test nginx:alpine
printf 'apiVersion: v1\nkind: Pod\nmetadata: {name: p}\nspec:\n  containers:\n    - name: c\n      image: nginx\n      securityContext: {privileged: true}\n' > pod.yaml
snyk iac test pod.yaml
```

</details>

**Check:** the infrastructure scan flags the privileged container.

## Exercise 5: Ignore a finding responsibly (advanced)

Accept one finding, with a reason and an expiry date.

<details markdown="1">
<summary>Solution</summary>

```bash
snyk ignore --id=<issue-id> --expiry=2027-03-31 --reason='not reachable from our code'
```

</details>

**Check:** the `.snyk` file records the reason and date.

## Clean up

```bash
cd /tmp && rm -rf /tmp/snyk-practice
```

## Go further

- [Snyk CLI documentation](https://docs.snyk.io/snyk-cli)
