#!/bin/sh
# Like systemd with Restart=always: starts the orders service again when it stops.
while true; do
  sh /app/orders.sh
  sleep 1
done
