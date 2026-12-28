# shellcheck shell=bash
tf() {
  "$WORK/terraform.sh" "$@"
}

database_id() {
  tf show -json | sed -n 's/.*"address":"terraform_data\.'"$1"'"[^}]*"id":"\([^"]*\)".*/\1/p'
}

break_it() {
  docker pull -q hashicorp/terraform:1.14 >/dev/null
  tf init >/dev/null
  tf apply -auto-approve >/dev/null
  database_id db >"$WORK/.database-id"
  # A colleague gave the resource a better name.
  sed 's/"db"/"orders"/' "$WORK/main.tf" >"$WORK/new" && mv "$WORK/new" "$WORK/main.tf"
  echo "Go to labs/.work/$LAB and run: ./terraform.sh plan"
}

check_it() {
  local code=0
  grep -q '"orders"' "$WORK/main.tf" || not_fixed "keep the new name, orders."
  tf plan -detailed-exitcode >/dev/null 2>&1 || code=$?
  [ "$code" = 0 ] || not_fixed "terraform plan still wants to change something, or the change is not applied yet."
  [ "$(database_id orders)" = "$(cat "$WORK/.database-id")" ] ||
    not_fixed "this is a new, empty database. The old one was destroyed. Start again with: ./labs/lab.sh start $LAB"
  fixed "The database has its new name and is still the same one."
}

fix_it() {
  cat >>"$WORK/main.tf" <<'TF'

moved {
  from = terraform_data.db
  to   = terraform_data.orders
}
TF
  tf plan
  tf apply -auto-approve
}
