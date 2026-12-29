# Step 6: Release while people use the app, and undo a bad release

A release should be boring. In this step visitors use your app the whole time, and you count how many of them see an error. The goal is 0.

## Create some visitors

```bash
cd ~/devops-path && export KUBECONFIG=~/devops-path/kubeconfig
cat > visit.sh <<'SH'
#!/usr/bin/env bash
# Visit the app again and again, and count the visits that failed
total=0 failed=0
end=$((SECONDS + ${1:-30}))
while [ "$SECONDS" -lt "$end" ]; do
  total=$((total + 1))
  curl -fsS -m 2 -o /dev/null http://localhost:8081 2>/dev/null || failed=$((failed + 1))
  sleep 0.05
done
echo "$total visits, $failed failed"
SH
chmod +x visit.sh
```

## Prepare the app to be replaced

Kubernetes starts a new Pod, waits until it is ready, and only then stops an old one. There is one trap: for a moment, visitors are still sent to the Pod that is stopping. So the old Pod must wait a few seconds before it stops:

```bash
cat > patch.yaml <<'YAML'
spec:
  strategy:
    rollingUpdate: { maxUnavailable: 0, maxSurge: 1 } # never fewer Pods than we asked for
  template:
    spec:
      containers:
        - name: hello
          lifecycle:
            preStop: { sleep: { seconds: 5 } } # finish the last visitors first
YAML
kubectl patch deployment hello --patch-file patch.yaml
kubectl rollout status deployment/hello --timeout 120s
```

## Release version 1.1.0

Start the visitors in the background, then release in the middle of it:

```bash
docker build -q -t hello:1.1.0 --build-arg VERSION=1.1.0 .
kind load docker-image hello:1.1.0 --name devops-path

./visit.sh 40 > visits.txt &
kubectl set image deployment/hello hello=hello:1.1.0
kubectl rollout status deployment/hello --timeout 120s
wait
cat visits.txt
curl http://localhost:8081
```

```text
... visits, 0 failed
Hello from version 1.1.0
```

**Check:** nobody saw an error.

```bash
grep -q ' 0 failed' visits.txt
```

## Release a broken version

Now a version goes out that starts, but is not healthy. It happens to every team.

```bash
sed 's/return 200, "ok\\n"/return 500, "no database\\n"/' app.py > broken.py
cat > broken.Dockerfile <<'DOCKER'
FROM hello:1.1.0
COPY broken.py app.py
ENV VERSION=1.2.0
DOCKER
docker build -q -t hello:1.2.0 -f broken.Dockerfile .
kind load docker-image hello:1.2.0 --name devops-path

./visit.sh 40 > visits.txt &
kubectl set image deployment/hello hello=hello:1.2.0
kubectl rollout status deployment/hello --timeout 20s || echo "The release is stuck"
kubectl get pods
```

One new Pod says `0/1`: it runs, but it is not ready. Kubernetes does not send it visitors, and does not stop the old Pods. The release waits, and your users notice nothing.

Go back to the version that worked:

```bash
kubectl rollout undo deployment/hello
kubectl rollout status deployment/hello --timeout 120s
wait
cat visits.txt
```

**Check:** the old version runs, and again nobody saw an error.

```bash
grep -q ' 0 failed' visits.txt
curl -fsS http://localhost:8081 | grep -q 'version 1.1.0'
rm broken.py broken.Dockerfile patch.yaml visits.txt
git add visit.sh
git commit -m "test: count failed visits during a release"
```

`rollout undo` is the fire extinguisher. Afterwards, also undo the change in Git (step 1), or the next release brings the bug back.

## What you learned

- A release without downtime is not luck. It needs a readiness probe, a spare Pod, and a Pod that waits before it stops
- The readiness probe is what stopped the bad version. If it always says "ok", it protects nobody
- Going back must be one command, and you should have tried it before you need it

**Go deeper:** [Kubernetes exercises](../topics/k8s/practice/README.md) · Repair a real one: [502 Bad Gateway after every deployment](../labs/nginx-502-after-deploy/README.md)

**Next:** [Step 7: Helm](./07-helm.md)
