#!/usr/bin/env bash
# Start pi with the herdr integration extension loaded, bound into the sandbox
# as `pi` ahead of the real binary. The extension reports the session to herdr
# (needed to fork it) without installing anything into the host's ~/.pi.

set -euo pipefail

self_dir="$(cd "$(dirname "$0")" && pwd)"
real=
while IFS= read -r candidate; do
  [ "$(dirname "$candidate")" = "$self_dir" ] && continue
  real="$candidate"
  break
done < <(type -ap pi)
if [ -z "$real" ]; then
  echo "pi: real pi binary not found in PATH" >&2
  exit 127
fi

ext="${HERDR_INTEGRATIONS_DIR:-}/pi/herdr-agent-state.ts"
installed="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}/extensions/herdr-agent-state.ts"

# Subcommands take no -e, and an extension installed by the user wins.
case "${1:-}" in
  install | remove | uninstall | update | list | config | auth | mcp) ;;
  *)
    if [ "${HERDR_ENV:-}" = 1 ] && [ -f "$ext" ] && [ ! -e "$installed" ]; then
      set -- -e "$ext" "$@"
    fi
    ;;
esac

exec "$real" "$@"
