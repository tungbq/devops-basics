# shellcheck shell=bash
api() {
  curl -fsS -g -m 5 "http://127.0.0.1:18110/$1"
}

is_queued() {
  api 'queue/api/json?tree=items[why]' | grep -q docker-agent
}

has_passed() {
  api 'job/deploy-shop/api/json?tree=builds[result]' | grep -q SUCCESS
}

break_it() {
  compose up -d --quiet-pull
  echo "Jenkins needs about a minute to start"
  retry 180 is_queued
  echo "Open http://localhost:18110 in your browser. No login needed."
}

check_it() {
  retry 20 has_passed || not_fixed "no build of deploy-shop has passed. Jenkins says: $(api 'queue/api/json?tree=items[why]' | sed -n 's/.*"why":"\([^"]*\)".*/\1/p')"
  fixed "The build found a machine and passed."
}

fix_it() {
  compose exec -T jenkins bash -euc '
    curl -fsS -o /tmp/cli.jar http://localhost:8080/jnlpJars/jenkins-cli.jar
    cli() { java -jar /tmp/cli.jar -s http://localhost:8080/ -http "$@"; }
    cli get-job deploy-shop | sed "s|<assignedNode>docker-agent<|<assignedNode>docker<|" >/tmp/job.xml
    cli update-job deploy-shop </tmp/job.xml
  '
}
