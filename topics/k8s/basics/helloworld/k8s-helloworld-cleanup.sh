#!/bin/bash

console_log() {
  echo ">>> [Kubernetes] $1"
}

kill_port() {
  ### Find the port-forward that k8s-helloworld.sh left running in the background
  PID=$(pgrep -f 'port-forward service/nginx-service')

  # If the pgrep command does not find any processes, exit the function
  if [ -z "$PID" ]; then
    return
  fi

  console_log "Killing $PID"
  kill $PID
}

console_log "Cleanup Kubernetes Demo!"

kill_port

kubectl delete -f "nginx-deployment.yaml"
kubectl delete -f "nginx-service.yaml"
