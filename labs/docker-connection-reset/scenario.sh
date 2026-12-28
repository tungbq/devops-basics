# shellcheck shell=bash
break_it() {
  compose up -d --quiet-pull
  retry 20 sh -c "docker compose -p lab-$LAB logs shop | grep -q listening"
  echo "Try it: curl http://localhost:18101"
}

check_it() {
  retry 10 curl -fsS -m 3 http://127.0.0.1:18101 || not_fixed "curl http://localhost:18101 does not answer."
  fixed "The shop answers from outside its container."
}

fix_it() {
  sed 's/LISTEN_ADDRESS: 127.0.0.1/LISTEN_ADDRESS: 0.0.0.0/' "$WORK/compose.yaml" >"$WORK/new" && mv "$WORK/new" "$WORK/compose.yaml"
  compose up -d
}
