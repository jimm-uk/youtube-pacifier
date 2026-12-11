#!/bin/sh
# Copy the extension + tests into the test VM and run one test script there.
# Nothing runs on the host except the copy.
#   tests/extension/vm-run.sh e2e.mjs [args...]
#   tests/extension/vm-run.sh --test           (unit tests)
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# VM name and guest paths: tests/extension/vm.env (local; copy vm.env.example).
[ -f "$ROOT/tests/extension/vm.env" ] && . "$ROOT/tests/extension/vm.env"
VM=${VM:-pacifier-test}
GUEST_NODE=${GUEST_NODE:-'~/pacifier-test/node/bin/node'}
GUEST_BRAVE=${GUEST_BRAVE:-'~/Applications/Brave Browser.app/Contents/MacOS/Brave Browser'}
# VM_SSH set: a VM reached over ssh instead of Lima.
if [ -n "${VM_SSH:-}" ]; then
  tar -C "$ROOT" -cf - extension tests |
    ssh "$VM_SSH" 'rm -rf /tmp/pacifier && mkdir -p /tmp/pacifier && tar -C /tmp/pacifier -xf -'
  # ssh joins its arguments into one string for the guest's shell, so quote them.
  args=
  for a in "$GUEST_NODE" "$GUEST_BRAVE" "$@"; do
    args="$args '$(printf %s "$a" | sed "s/'/'\\\\''/g")'"
  done
  exec ssh "$VM_SSH" "sh /tmp/pacifier/tests/extension/guest-run.sh $args"
fi
limactl shell "$VM" -- rm -rf /tmp/pacifier /tmp/pacifier-ext /tmp/pacifier-tests
limactl copy -r "$ROOT/extension" "$VM:/tmp/pacifier-ext" >/dev/null
limactl copy -r "$ROOT/tests" "$VM:/tmp/pacifier-tests" >/dev/null
limactl shell "$VM" -- sh -c '
  mkdir -p /tmp/pacifier && mv /tmp/pacifier-ext /tmp/pacifier/extension && mv /tmp/pacifier-tests /tmp/pacifier/tests
  exec sh /tmp/pacifier/tests/extension/guest-run.sh "$@"
' sh "$GUEST_NODE" "$GUEST_BRAVE" "$@"
