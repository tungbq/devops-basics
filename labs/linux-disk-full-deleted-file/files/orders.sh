#!/bin/sh
# The orders service. It opens its log file once and keeps it open.
exec 3>>/var/log/shop/orders.log
while true; do
  echo "$(date) order received" >&3
  sleep 1
done
