# shellcheck shell=bash
NAMESPACE=lab-service

k() {
  kubectl --kubeconfig "$KUBECONFIG_FILE" --namespace "$NAMESPACE" "$@"
}

break_it() {
  use_cluster
  k create namespace "$NAMESPACE"
  k apply -f "$WORK/shop.yaml"
  k rollout status deployment/shop --timeout=120s
  k wait --for=condition=Ready pod/client --timeout=120s
  show_cluster_help "$NAMESPACE"
  echo "Then try it: kubectl exec client -- wget -qO- -T 3 http://shop"
}

check_it() {
  [ -n "$(k get endpointslices -l kubernetes.io/service-name=shop -o jsonpath='{.items[*].endpoints[*].addresses[*]}')" ] ||
    not_fixed "the Service 'shop' has no endpoints."
  retry 10 k exec client -- wget -qO- -T 3 http://shop ||
    not_fixed "the Service has endpoints, but the client gets no answer from http://shop."
  fixed "The client reaches the shop through its Service."
}

fix_it() {
  k patch service shop --type=merge -p '{"spec":{"selector":{"app":"shop"},"ports":[{"port":80,"targetPort":8080}]}}'
}

clean_up() {
  remove_namespace "$NAMESPACE"
}
