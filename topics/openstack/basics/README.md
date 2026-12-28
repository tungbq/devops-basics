# Getting started with OpenStack

Install OpenStack on a Kubernetes cluster with the openstack-helm charts.

Deploy openstack on Kubernetes.
Documentation: https://docs.openstack.org/openstack-helm/latest/install/index.html

## Deploy on k8s cluster (with Helm)

> **The script below no longer works.** The OpenStack project merged `openstack-helm-infra` into `openstack-helm` and removed the `tools/deployment` scripts it calls. Follow the [official installation guide](https://docs.openstack.org/openstack-helm/latest/install/index.html) instead.

- Run command:

```
cd topics/openstack/basics
chmod +x cleanup.sh
./cleanup.sh

chmod +x openstack-helm.sh
./openstack-helm.sh
```
