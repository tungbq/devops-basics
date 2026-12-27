# shellcheck shell=bash
inside() {
  compose exec -T server "$@"
}

break_it() {
  compose up -d --quiet-pull
  retry 20 inside test -s /var/log/shop/orders.log
  # The log grew until the disk was full, then a colleague deleted it.
  inside sh -c 'dd if=/dev/zero bs=1M count=60 >>/var/log/shop/orders.log 2>/dev/null || true; rm /var/log/shop/orders.log'
  echo "Log in to the server: docker exec -it lab-$LAB-server-1 sh"
}

check_it() {
  local used size
  used=$(inside df -P /var/log/shop | awk 'NR == 2 { sub("%", "", $5); print $5 }')
  [ "$used" -lt 50 ] || not_fixed "/var/log/shop is still $used% full."
  inside test -f /var/log/shop/orders.log ||
    not_fixed "there is space again, but the orders service still writes to the deleted file."
  size=$(inside stat -c %s /var/log/shop/orders.log)
  sleep 3
  [ "$(inside stat -c %s /var/log/shop/orders.log)" -gt "$size" ] || not_fixed "the orders service no longer writes its log."
  fixed "The disk has space and the orders service writes its log."
}

fix_it() {
  inside pkill -f '^sh /app/orders.sh'
  retry 10 inside test -s /var/log/shop/orders.log
}
