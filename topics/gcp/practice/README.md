# GCP practice

Start with Cloud Storage and Pub/Sub on local emulators, with no account and no cost. Then move on to the real-project labs below.

**You need:** Docker and `curl`. Ports 14443 and 18085 must be free.

```bash
mkdir -p /tmp/gcp-practice && cd /tmp/gcp-practice
docker run -d --name gcs -p 127.0.0.1:14443:4443 fsouza/fake-gcs-server -scheme http
docker run -d --name pubsub -p 127.0.0.1:18085:8085 gcr.io/google.com/cloudsdktool/google-cloud-cli:emulators \
  gcloud beta emulators pubsub start --host-port=0.0.0.0:8085 --project=demo
GCS=http://localhost:14443
PS=http://localhost:18085/v1/projects/demo
until curl -fsS "$GCS/storage/v1/b?project=demo" >/dev/null 2>&1 && curl -fsS "$PS/topics" >/dev/null 2>&1; do sleep 2; done
```

## Exercise 1: Create a bucket and upload (beginner)

Use the Cloud Storage JSON API.

<details markdown="1">
<summary>Solution</summary>

```bash
curl -fsS "$GCS/storage/v1/b?project=demo" -H 'Content-Type: application/json' -d '{"name":"practice-reports"}' >/dev/null
echo 'quarterly numbers' | curl -fsS "$GCS/upload/storage/v1/b/practice-reports/o?uploadType=media&name=report.txt" --data-binary @- >/dev/null
```

</details>

**Check:**

```bash
curl -fsS "$GCS/storage/v1/b/practice-reports/o/report.txt?alt=media" | grep 'quarterly numbers'
```

## Exercise 2: Publish and receive (intermediate)

Create a topic and a subscription, publish one message and read it.

<details markdown="1">
<summary>Solution</summary>

```bash
curl -fsS -X PUT "$PS/topics/deploys" >/dev/null
curl -fsS -X PUT "$PS/subscriptions/audit" -H 'Content-Type: application/json' -d '{"topic":"projects/demo/topics/deploys"}' >/dev/null
curl -fsS "$PS/topics/deploys:publish" -H 'Content-Type: application/json' \
  -d "{\"messages\":[{\"data\":\"$(printf 'api 1.2 deployed' | base64)\"}]}" >/dev/null
curl -fsS "$PS/subscriptions/audit:pull" -H 'Content-Type: application/json' -d '{"maxMessages":1}' > pulled.json
```

</details>

**Check:**

```bash
sed -n 's/.*"data": *"\([^"]*\)".*/\1/p' pulled.json | base64 -d | grep 'api 1.2 deployed'
```

## Exercise 3: Fan out (intermediate)

A second subscriber must also receive every new message.

<details markdown="1">
<summary>Solution</summary>

Each subscription gets its own copy.

```bash
curl -fsS -X PUT "$PS/subscriptions/billing" -H 'Content-Type: application/json' -d '{"topic":"projects/demo/topics/deploys"}' >/dev/null
curl -fsS "$PS/topics/deploys:publish" -H 'Content-Type: application/json' -d "{\"messages\":[{\"data\":\"$(printf hello | base64)\"}]}" >/dev/null
for s in audit billing; do
  curl -fsS "$PS/subscriptions/$s:pull" -H 'Content-Type: application/json' -d '{"maxMessages":10}' > "$s.json"
done
```

</details>

**Check:**

```bash
grep "$(printf hello | base64)" audit.json && grep "$(printf hello | base64)" billing.json
```

## Clean up

```bash
docker rm -f -v gcs pubsub
cd /tmp && rm -rf /tmp/gcp-practice
```

## Real project labs

These need a Google Cloud account and can cost money. Delete what you create.

### Lab 1: Compute Engine VM

1. Create a Compute Engine VM using `gcloud compute instances create`
2. SSH into the VM: `gcloud compute ssh my-vm --zone=us-central1-a`
3. Install nginx on the VM
4. Open port 80 in the firewall: `gcloud compute firewall-rules create allow-http --allow=tcp:80`
5. Visit the VM's external IP in a browser
6. Clean up: delete the VM and firewall rule

**Reference**: https://cloud.google.com/compute/docs/instances/create-start-instance

---

### Lab 2: GKE Autopilot Cluster

1. Create a GKE Autopilot cluster in `us-central1`
2. Configure `kubectl` to use the new cluster
3. Deploy the Google sample app: `kubectl create deployment hello-app --image=us-docker.pkg.dev/google-samples/containers/gke/hello-app:1.0`
4. Expose it with a LoadBalancer service
5. Access the app via the external IP
6. Scale the deployment to 3 replicas
7. Clean up: delete the cluster

**Reference**: https://cloud.google.com/kubernetes-engine/docs/deploy-app-cluster

---

### Lab 3: Cloud Run Deployment

1. Create a simple Dockerfile for a "Hello World" HTTP server
2. Build and push it to Artifact Registry
3. Deploy to Cloud Run with `--allow-unauthenticated`
4. Test the URL that Cloud Run provides
5. Update the service with a new image revision
6. Split traffic 50/50 between two revisions

**Reference**: https://cloud.google.com/run/docs/quickstarts/build-and-deploy

---

### Lab 4: Cloud Build CI/CD Pipeline

1. Fork a sample application repository
2. Create a `cloudbuild.yaml` that:
   - Builds a Docker image
   - Runs tests
   - Pushes to Artifact Registry
   - Deploys to Cloud Run
3. Connect Cloud Build to your repository
4. Trigger a build by pushing a commit
5. Observe the build logs in Cloud Console

**Reference**: https://cloud.google.com/build/docs/quickstart-build

---

### Lab 5: Infrastructure with Terraform on GCP

1. Create a Terraform configuration that provisions:
   - A VPC network with a subnet
   - A GCS bucket
   - A Compute Engine VM in the VPC
2. Store Terraform state in a GCS backend
3. Run `tofu init`, `tofu plan`, `tofu apply`
4. Verify resources in GCP Console
5. Run `tofu destroy` to clean up

**Reference**: https://registry.terraform.io/providers/hashicorp/google/latest/docs
