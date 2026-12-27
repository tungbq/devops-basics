# Break-and-fix labs

Something is broken. Find out why, repair it, and let a check tell you whether you did.

Each lab is a problem from real work: a small system that fails, the error you would see, hints, and a solution that explains the cause. Everything runs on your own computer, with no cloud account.

## How it works

```bash
git clone https://github.com/tungbq/devops-basics.git && cd devops-basics

./labs/lab.sh start docker-connection-reset   # set up the broken system
./labs/lab.sh check docker-connection-reset   # did you fix it?
./labs/lab.sh stop docker-connection-reset    # remove everything
```

Try to find the cause before you open a hint. If you get stuck, every page has a full solution.

**You need:** Docker with Compose, `curl` and Bash, on Linux, macOS or Windows with WSL. The Kubernetes labs also need [kind](https://kind.sigs.k8s.io/) and `kubectl`.

## Labs

| Lab | Tool | Level |
|---|---|---|
| [Port is published, but curl says connection reset by peer](./docker-connection-reset/README.md) | Docker | Beginner |
| [Container stops with exit code 137](./docker-exit-code-137/README.md) | Docker | Intermediate |
| [No space left on device, but du finds no large files](./linux-disk-full-deleted-file/README.md) | Linux | Intermediate |
| [502 Bad Gateway after every deployment](./nginx-502-after-deploy/README.md) | Nginx | Intermediate |
| [Unable to get local issuer certificate](./tls-missing-intermediate/README.md) | TLS | Intermediate |
| [Service does not answer, but the Pods are running](./kubernetes-service-no-endpoints/README.md) | Kubernetes | Beginner |
| [Pod keeps restarting: Liveness probe failed](./kubernetes-liveness-probe-restarts/README.md) | Kubernetes | Intermediate |
| [Plan wants to destroy a renamed resource](./terraform-rename-destroys-resource/README.md) | Terraform | Beginner |
| [Playbook reports changed on every run](./ansible-changes-on-every-run/README.md) | Ansible | Beginner |
| [Build stays in the queue: doesn't have label](./jenkins-build-stuck-in-queue/README.md) | Jenkins | Beginner |

## Good to know

- Your files are in `labs/.work/<lab>/`. `start` always begins with a fresh copy, and `stop` deletes it
- Ports 18101 to 18110 are used, and only your own computer can reach them
- The Kubernetes labs share one cluster. To delete it: `kind delete cluster --name devops-labs`

## Add a lab

Have you spent an evening on a strange error? Turn it into a lab. Copy a folder in `labs/` and change:

- `files/`: the broken system
- `scenario.sh`: `break_it` starts it, `check_it` calls `not_fixed` or `fixed`, `fix_it` applies the solution
- `README.md`: the story, what you see, hints, cause and fix

Then run `./labs/lab.sh test <lab>`. It proves that the check fails before the fix and passes after it. The same test runs on every pull request.
