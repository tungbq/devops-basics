# shellcheck shell=bash
# Shared by all labs. LABS, LAB and WORK are set by lab.sh.

not_fixed() {
  echo "Not fixed yet: $*"
  exit 10
}

fixed() {
  echo "Fixed. $*"
}

# retry <seconds> <command...>: wait until the command succeeds
retry() {
  local end=$((SECONDS + $1))
  shift
  until "$@" >/dev/null 2>&1; do
    if [ "$SECONDS" -ge "$end" ]; then return 1; fi
    sleep 1
  done
}

compose() {
  docker compose --project-name "lab-$LAB" --project-directory "$WORK" "$@"
}

# Labs that need more than this define their own clean_up.
clean_up() {
  if [ -f "$WORK/compose.yaml" ]; then
    compose down --volumes --timeout 1 >/dev/null 2>&1
  fi
}

# Kubernetes labs share one kind cluster and never touch your own kubectl settings.
CLUSTER=devops-labs
KUBECONFIG_FILE="$LABS/.work/kubeconfig"

use_cluster() {
  if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
    kind create cluster --name "$CLUSTER" --kubeconfig "$KUBECONFIG_FILE" --wait 120s
  fi
  kind export kubeconfig --name "$CLUSTER" --kubeconfig "$KUBECONFIG_FILE" >/dev/null 2>&1
  export KUBECONFIG="$KUBECONFIG_FILE"
}

show_cluster_help() {
  echo
  echo "Run this first, so kubectl uses the lab cluster:"
  echo "  export KUBECONFIG=$KUBECONFIG_FILE"
  echo "  kubectl config set-context --current --namespace=$1"
}

remove_namespace() {
  if [ -f "$KUBECONFIG_FILE" ] && kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
    kubectl --kubeconfig "$KUBECONFIG_FILE" delete namespace "$1" --ignore-not-found --timeout=60s >/dev/null
  fi
}
