# shellcheck shell=bash
wait_for_end() {
  docker wait "$(compose ps -aq import)" >/dev/null
}

break_it() {
  local attempt
  # Docker sometimes misses that the kernel stopped a container. The hint needs it.
  for attempt in 1 2 3 4 5; do
    compose up -d --quiet-pull --force-recreate
    wait_for_end
    if [ "$(docker inspect "$(compose ps -aq import)" --format '{{.State.OOMKilled}}')" = true ]; then break; fi
    echo "Attempt $attempt: Docker did not record the reason, trying again"
  done
  echo "The import has stopped. Look at it: docker ps -a"
}

check_it() {
  local id
  compose up -d --force-recreate >/dev/null 2>&1
  wait_for_end
  id=$(compose ps -aq import)
  [ "$(docker inspect "$id" --format '{{.HostConfig.Memory}}')" = 67108864 ] ||
    not_fixed "the memory limit must stay at 64 MB, there is no more on this server."
  [ "$(docker inspect "$id" --format '{{.State.ExitCode}}')" = 0 ] ||
    not_fixed "the import ended with exit code $(docker inspect "$id" --format '{{.State.ExitCode}}')."
  compose logs import | grep -q 'Imported 1000000 orders, total 54499600' ||
    not_fixed "the import finished, but not with all 1000000 orders and the right total."
  fixed "One million orders imported within 64 MB."
}

fix_it() {
  cat >"$WORK/import_orders.py" <<'PY'
print("Importing orders")

count = total = 0
with open("/tmp/orders.csv") as export:
    for line in export:
        number, price = line.strip().split(",")
        count += 1
        total += int(price)

print(f"Imported {count} orders, total {total}")
PY
}
