#!/usr/bin/env bash
# Break-and-fix labs. Each lab starts something broken for you to repair.
set -euo pipefail

LABS=$(cd "$(dirname "$0")" && pwd)
export LABS

usage() {
  cat <<TEXT
Usage: ./labs/lab.sh <command> [lab]

  list          show all labs
  start <lab>   set up the broken system
  check <lab>   see whether you fixed it
  solve <lab>   apply the solution for you
  stop <lab>    remove everything the lab created
  test <lab>    prove the lab works: broken, solved, removed
TEXT
}

# Run one function of a lab in a shell of its own, which stops at the first error.
call() {
  LAB=$1 WORK="$LABS/.work/$1" \
    bash -euo pipefail -c '. "$LABS/common.sh"; . "$LABS/$LAB/scenario.sh"; "$0"' "$2"
}

start() {
  stop "$1"
  mkdir -p "$LABS/.work/$1"
  if [ -d "$LABS/$1/files" ]; then cp -R "$LABS/$1/files/." "$LABS/.work/$1/"; fi
  call "$1" break_it
}

stop() {
  call "$1" clean_up
  rm -rf "$LABS/.work/$1"
}

test_lab() {
  local code=0
  echo "== $1: start"
  start "$1"
  echo "== $1: must be broken"
  call "$1" check_it || code=$?
  # 10 means "not fixed yet". Anything else is a problem with the lab itself.
  if [ "$code" -ne 10 ]; then
    echo "FAIL $1: check ended with $code before the fix, expected 10"
    return 1
  fi
  echo "== $1: solve"
  call "$1" fix_it
  call "$1" check_it
  stop "$1"
  echo "PASS $1"
}

command=${1:-help}
lab=${2:-}
case $command in
  list)
    for dir in "$LABS"/*/; do
      printf '%-38s %s\n' "$(basename "$dir")" "$(sed -n '1s/^# //p' "$dir/README.md")"
    done
    exit
    ;;
  start | check | solve | stop | test) ;;
  *) usage; exit ;;
esac

lab=${lab%/}
if [ ! -f "$LABS/$lab/scenario.sh" ]; then
  echo "Unknown lab: '$lab'. See ./labs/lab.sh list" >&2
  exit 2
fi
case $command in
  start)
    start "$lab"
    echo
    echo "The lab is running. Read labs/$lab/README.md, then run: ./labs/lab.sh check $lab"
    ;;
  check)
    if [ ! -d "$LABS/.work/$lab" ]; then
      echo "Start it first: ./labs/lab.sh start $lab" >&2
      exit 2
    fi
    call "$lab" check_it
    ;;
  solve) call "$lab" fix_it && call "$lab" check_it ;;
  stop) stop "$lab" && echo "Removed." ;;
  test) test_lab "$lab" ;;
esac
