# SonarQube practice

Run an analysis, read the findings, fix them and enforce a quality gate.

**You need:** Docker with at least 4 GB of memory, `curl` and `python3`. Port 19000 must be free. The server takes a few minutes to start.

```bash
mkdir -p /tmp/sonar-practice/src && cd /tmp/sonar-practice
chmod 755 . src
docker network create sonar-practice
docker run -d --name sonar --network sonar-practice -p 127.0.0.1:19000:9000 -e SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true sonarqube:community
api() { curl -fsS -u "admin:${PASS:-admin}" "http://localhost:19000/api/$1" "${@:2}"; }
until curl -fsS http://localhost:19000/api/system/status 2>/dev/null | grep '"UP"'; do sleep 5; done
```

## Exercise 1: Secure the account and create a token (beginner)

Change the default admin password, then create an analysis token.

<details markdown="1">
<summary>Solution</summary>

```bash
api users/change_password -d login=admin -d previousPassword=admin -d 'password=Practice-only-123!'
PASS='Practice-only-123!'
TOKEN=$(api user_tokens/generate -d name=practice | python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])')
```

</details>

**Check:** the old password no longer works.

```bash
! curl -fsS -u admin:admin -X POST 'http://localhost:19000/api/user_tokens/generate?name=x' >/dev/null 2>&1
test -n "$TOKEN"
```

## Exercise 2: Analyse some code (beginner)

Scan this file as project `demo`.

```bash
cat > src/app.py <<'PY'
import hashlib

def login(user, password):
    admin_password = "SuperSecret123"
    if password == password:
        return hashlib.md5(password.encode()).hexdigest()
    return None
PY
```

<details markdown="1">
<summary>Solution</summary>

SonarSource's npm scanner runs on both x86 and ARM.

```bash
scan() {
  docker run --rm --network sonar-practice -e SONAR_HOST_URL=http://sonar:9000 -e SONAR_TOKEN="$TOKEN" \
    -v "$PWD:/usr/src" -w /usr/src node:22 npx --yes @sonar/scan -Dsonar.projectKey=demo -Dsonar.sources=src -Dsonar.working.directory=/tmp/scannerwork -Dsonar.qualitygate.wait="${1:-false}"
}
scan
sleep 15
```

</details>

**Check:**

```bash
api 'measures/component?component=demo&metricKeys=ncloc' | grep '"metric":"ncloc"'
```

## Exercise 3: Read the findings (intermediate)

List the problems SonarQube found.

<details markdown="1">
<summary>Solution</summary>

```bash
api 'issues/search?componentKeys=demo&resolved=false' | python3 -c '
import json, sys
for issue in json.load(sys.stdin)["issues"]:
    print(issue["rule"], issue.get("line"), issue["message"])
' | tee issues.txt
```

</details>

**Check:**

```bash
test -s issues.txt
```

## Exercise 4: Fix them (intermediate)

Change the code until the analysis reports no open issues.

<details markdown="1">
<summary>Solution</summary>

Read secrets from the environment, and use a slow, salted hash for passwords.

```bash
cat > src/app.py <<'PY'
import hashlib
import os

def hash_password(password):
    salt = os.urandom(16)
    return salt + hashlib.scrypt(password.encode(), salt=salt, n=16384, r=8, p=1)
PY
scan
sleep 15
```

</details>

**Check:**

```bash
api 'issues/search?componentKeys=demo&resolved=false' | grep '"total":0'
```

## Exercise 5: Fail the build on the quality gate (advanced)

Make the scanner wait for the gate, so CI can stop on a bad result.

<details markdown="1">
<summary>Solution</summary>

```bash
scan true
```

</details>

**Check:** the gate passed, and the command exited with code 0.

```bash
api 'qualitygates/project_status?projectKey=demo' | grep '"status":"OK"'
```

## Clean up

```bash
docker rm -f -v sonar
docker network rm sonar-practice
cd /tmp && rm -rf /tmp/sonar-practice
```

## Go further

- [SonarQube documentation](https://docs.sonarsource.com/sonarqube-community-build/)
