# shellcheck shell=bash
answers() {
  curl -fsS -m 8 http://127.0.0.1:18104 | grep -qx "release $1"
}

is_502() {
  [ "$(curl -s -m 8 -o /dev/null -w '%{http_code}' http://127.0.0.1:18104)" = 502 ]
}

break_it() {
  compose up -d --quiet-pull
  retry 20 answers 1
  "$WORK/deploy.sh"
  # The first requests can time out (504) until Linux forgets the old address
  retry 60 is_502
  echo "Try it: curl http://localhost:18104"
}

check_it() {
  local release
  "$WORK/deploy.sh" >/dev/null 2>&1
  release=$(sed -n 's/RELEASE=//p' "$WORK/.env")
  retry 20 answers "$release" ||
    not_fixed "I released version $release, and Nginx does not show it after 20 seconds: $(curl -sS -m 8 -o /dev/null -w 'HTTP %{http_code}' http://127.0.0.1:18104)."
  fixed "Nginx found version $release by itself."
}

fix_it() {
  cat >"$WORK/nginx.conf" <<'CONF'
server {
  listen 80;
  resolver 127.0.0.11 valid=5s;

  location / {
    set $app http://app:3000;
    proxy_pass $app;
    proxy_connect_timeout 5s;
  }
}
CONF
  compose restart web
}
