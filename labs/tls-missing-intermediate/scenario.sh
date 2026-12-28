# shellcheck shell=bash
request() {
  curl -sS -m 5 --cacert "$WORK/certs/root.crt" --resolve shop.test:18105:127.0.0.1 https://shop.test:18105
}

break_it() {
  mkdir -p "$WORK/certs"
  docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$WORK:/work" --entrypoint sh alpine/openssl:3.5.4 /work/make-certs.sh 2>/dev/null
  rm "$WORK/make-certs.sh"
  compose up -d --quiet-pull
  retry 20 curl -sk -m 3 https://127.0.0.1:18105
  echo "Try it from labs/.work/$LAB:"
  echo "  curl --cacert certs/root.crt --resolve shop.test:18105:127.0.0.1 https://shop.test:18105"
}

check_it() {
  local error
  [ "$(grep -c BEGIN "$WORK/certs/root.crt")" = 1 ] || not_fixed "certs/root.crt is what your visitors have. You cannot change it."
  retry 5 request || {
    error=$(request 2>&1 || true)
    not_fixed "$(echo "$error" | head -n 1)"
  }
  fixed "Clients that only know the root certificate trust the shop."
}

fix_it() {
  cat "$WORK/certs/server.crt" "$WORK/certs/intermediate.crt" >"$WORK/certs/fullchain.crt"
  sed 's|/certs/server.crt|/certs/fullchain.crt|' "$WORK/nginx.conf" >"$WORK/new" && cat "$WORK/new" >"$WORK/nginx.conf"
  compose restart web
}
