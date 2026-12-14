#!/usr/bin/env bash
# Check whether cursor/plugins/pstack or the backnotprop/pstack mirror moved
# past the baseline recorded in UPSTREAM.md.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.."
UPSTREAM_FILE="$ROOT/UPSTREAM.md"
[ -f "$UPSTREAM_FILE" ] || { echo "error: UPSTREAM.md not found" >&2; exit 2; }
baseline=$(sed -n 's/^- Upstream version: *\([^ ]*\).*/\1/p' "$UPSTREAM_FILE" | head -1)
[ -n "$baseline" ] || { echo "error: cannot read upstream version from UPSTREAM.md" >&2; exit 2; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if ! git clone --quiet --depth 1 --filter=blob:none --sparse https://github.com/cursor/plugins.git "$tmp/cursor" >/dev/null 2>&1; then
  echo "error: could not clone cursor/plugins (network or git unavailable)" >&2
  exit 2
fi
git -C "$tmp/cursor" sparse-checkout set pstack >/dev/null 2>&1
if ! git clone --quiet --depth 1 https://github.com/backnotprop/pstack.git "$tmp/mirror" >/dev/null 2>&1; then
  echo "error: could not clone backnotprop/pstack (network or git unavailable)" >&2
  exit 2
fi

get_version() { sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$1" | head -1; }
upv=$(get_version "$tmp/cursor/pstack/plugin.json")
mirv=$(get_version "$tmp/mirror/plugin.json")

echo "local port baseline: $baseline"
echo "upstream pstack:     $upv"
echo "mirror backnotprop:  $mirv"

status=0
if [ "$upv" != "$baseline" ]; then
  echo "UPDATE AVAILABLE: upstream version changed ($baseline -> $upv). Review the upstream diff and port the changes."
  status=1
fi
if [ "$mirv" != "$upv" ]; then
  echo "NOTE: mirror version ($mirv) differs from upstream ($upv); compare against cursor/plugins directly."
fi
if [ "$status" -eq 0 ]; then
  echo "Up to date with the recorded baseline."
fi
exit "$status"
