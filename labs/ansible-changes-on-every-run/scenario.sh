# shellcheck shell=bash
inside() {
  compose exec -T server "$@"
}

play() {
  inside ansible-playbook playbook.yml
}

break_it() {
  compose up -d --build --quiet-pull
  play >/dev/null 2>&1
  play >/dev/null 2>&1
  echo "Run the playbook: docker exec lab-$LAB-server-1 ansible-playbook playbook.yml"
}

check_it() {
  local result before
  play >/dev/null 2>&1 || not_fixed "the playbook ends with an error."
  before=$(inside cat /var/log/shop-restarts.log | wc -l)
  result=$(play 2>/dev/null | grep 'ok=')
  echo "$result" | grep -q 'changed=0 ' || not_fixed "nothing was different, but the playbook reports:$(echo "$result" | grep -o ' changed=[0-9]*')."
  [ "$(inside cat /var/log/shop-restarts.log | wc -l)" = "$before" ] || not_fixed "the shop was restarted for no reason."
  [ "$(inside sort /etc/shop.conf | tr -d '\r' | paste -sd ' ' -)" = "max_connections=200 timezone=UTC" ] ||
    not_fixed "/etc/shop.conf must have each setting exactly once."
  inside test -d /srv/shop || not_fixed "/srv/shop is missing."
  # A server that starts from nothing must end up the same.
  inside rm -rf /srv/shop /etc/shop.conf
  play >/dev/null 2>&1 || not_fixed "the playbook fails on a new server."
  if ! inside test -d /srv/shop || ! inside grep -q '^max_connections=200' /etc/shop.conf; then
    not_fixed "the playbook no longer sets up a new server."
  fi
  fixed "The second run changes nothing, and a new server is set up correctly."
}

fix_it() {
  cat >"$WORK/new" <<'YAML'
- name: Configure the shop
  hosts: localhost
  connection: local
  gather_facts: false

  tasks:
    - name: Create the data folder
      ansible.builtin.file:
        path: /srv/shop
        state: directory
        mode: "0755"

    - name: Write the configuration
      ansible.builtin.copy:
        dest: /etc/shop.conf
        mode: "0644"
        content: |
          max_connections=200
          timezone=UTC
      notify: Restart the shop

  handlers:
    - name: Restart the shop
      ansible.builtin.shell: echo "$(date) restarted" >> /var/log/shop-restarts.log
YAML
  cat "$WORK/new" >"$WORK/playbook.yml"
}

clean_up() {
  if [ -f "$WORK/compose.yaml" ]; then
    compose down --volumes --rmi local --timeout 1 >/dev/null 2>&1
  fi
}
