# shellcheck shell=bash
NAMESPACE=lab-probe

k() {
  kubectl --kubeconfig "$KUBECONFIG_FILE" --namespace "$NAMESPACE" "$@"
}

restarts() {
  k get pods -l app=shop -o jsonpath='{.items[0].status.containerStatuses[0].restartCount}'
}

has_restarted() {
  [ "$(restarts)" -ge 1 ]
}

break_it() {
  use_cluster
  k create namespace "$NAMESPACE"
  k apply -f "$WORK/shop.yaml"
  echo "Waiting for the first restart"
  retry 90 has_restarted
  show_cluster_help "$NAMESPACE"
  echo "Then look at it: kubectl get pods --watch"
}

check_it() {
  [ -n "$(k get deployment shop -o jsonpath='{.spec.template.spec.containers[0].livenessProbe}')" ] ||
    not_fixed "the liveness probe is gone. Without it, a hung shop is never restarted."
  k rollout status deployment/shop --timeout=60s >/dev/null 2>&1 || not_fixed "the rollout does not finish."
  retry 45 k exec deployment/shop -- wget -qO- -T 2 http://127.0.0.1:8080 ||
    not_fixed "the shop never finishes starting, it was restarted $(restarts) times."
  [ "$(restarts)" = 0 ] || not_fixed "the shop answers now, but it was restarted $(restarts) times."
  fixed "The shop started without a restart and is still being watched."
}

fix_it() {
  k patch deployment shop --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/startupProbe","value":{"httpGet":{"path":"/","port":8080},"periodSeconds":3,"failureThreshold":20}}]'
  k rollout status deployment/shop --timeout=120s
}

clean_up() {
  remove_namespace "$NAMESPACE"
}
