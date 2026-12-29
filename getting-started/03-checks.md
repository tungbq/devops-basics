# Step 3: Catch bugs and unsafe packages with one command

You have a test, and an image that must start. Soon there are ten things to remember before every release, and somebody forgets one. Put them all into **one command**.

## Write the check

```bash
cd ~/devops-path
cat > check.sh <<'SH'
#!/usr/bin/env bash
# Everything that must be true before this app may be released
set -euo pipefail

echo "== Does the code do what we expect?"
python3 -m unittest

echo "== Does the image start and answer?"
docker build -q -t hello:check .
docker rm -f hello-check >/dev/null 2>&1 || true
docker run -d --name hello-check hello:check >/dev/null
trap 'docker rm -f hello-check >/dev/null' EXIT
for try in 1 2 3 4 5; do # it needs a moment to start
  sleep 1
  docker exec hello-check wget -qO- http://127.0.0.1:8080/health && break
  [ "$try" -lt 5 ] # give up after five tries
done

echo "== Does the image contain packages with known, serious holes?"
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock -v trivy-cache:/root/.cache \
  aquasec/trivy:0.74.0 image --quiet --severity CRITICAL --ignore-unfixed --exit-code 1 hello:check

echo "All checks passed"
SH
chmod +x check.sh
./check.sh
```

The last line must be `All checks passed`. The first run downloads a list of known security holes, so it takes longer.

`set -euo pipefail` makes the script stop at the first problem. Without it, a script can fail in the middle and still look successful.

## See it catch a bug

A check that never fails proves nothing. Break the app on purpose:

```bash
sed -i.bak 's/"ok\\n"/"okay\\n"/' app.py && rm app.py.bak
./check.sh || echo "Stopped: this version must not go out"
git restore app.py
```

The test fails, the script stops, and no image is created.

## See it catch an unsafe image

An old image has old packages, with holes that attackers know:

```bash
docker run --rm -v trivy-cache:/root/.cache aquasec/trivy:0.74.0 \
  image --quiet --severity CRITICAL --ignore-unfixed --exit-code 1 python:3.9-slim-buster \
  || echo "Stopped: do not use this image"
```

The table shows each package, the hole, and the version that repairs it.

**Check:** the good version passes again.

```bash
./check.sh | tail -1 | grep -qx 'All checks passed'
git add check.sh
git commit -m "test: check code, image and packages with one command"
```

## What you learned

- One command that everybody runs is better than a list that everybody forgets
- Break things on purpose to see if a check works
- An app that did not change can become unsafe, because new holes are found every day. Check it again regularly

**Go deeper:** [Trivy topic](../topics/trivy/README.md) · [Shell topic](../topics/shell/README.md) · [SonarQube topic](../topics/sonarqube/README.md)

**Next:** [Step 4: Pipeline](./04-pipeline.md)
