#!/bin/sh
# Runs inside the test VM; started by vm-run.sh.
#   guest-run.sh <node> <brave> <script>|--test [args...]
set -eu
node=$(printf %s "$1" | sed "s|^~|$HOME|"); brave=$(printf %s "$2" | sed "s|^~|$HOME|"); shift 2
cd /tmp/pacifier/tests/extension
if [ "$1" = "--test" ]; then exec "$node" --test unit.test.mjs; fi
script=$1; shift
exec "$node" "$script" "$brave" /tmp/pacifier/extension "$@"
