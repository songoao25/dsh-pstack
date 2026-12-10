#!/usr/bin/env bash
# Install pstack skills into a DSH skills directory.
# Usage: ./install.sh [--dest DIR] [--copy] [--list] [--uninstall] [--force]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/skills"
DEST="$HOME/.dsh/skills"
MODE="link"
ACTION="install"
FORCE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --dest) DEST="$2"; shift 2 ;;
    --copy) MODE="copy"; shift ;;
    --list) ACTION="list"; shift ;;
    --uninstall) ACTION="uninstall"; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

skills() { find "$SRC" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort; }

case "$ACTION" in
  list)
    echo "source: $SRC"
    echo "dest:   $DEST"
    skills | while read -r n; do
      state="missing"
      [ -e "$DEST/$n" ] || [ -L "$DEST/$n" ] && state="exists"
      printf '  %-40s %s\n' "$n" "$state"
    done
    ;;
  uninstall)
    skills | while read -r n; do
      if [ -L "$DEST/$n" ]; then rm -f "$DEST/$n"; echo "unlinked $DEST/$n";
      elif [ -d "$DEST/$n" ]; then echo "skip (real directory, not ours): $DEST/$n" >&2; fi
    done
    ;;
  install)
    mkdir -p "$DEST"
    skills | while read -r n; do
      target="$DEST/$n"
      if [ -L "$target" ]; then
        if [ "$(readlink "$target")" = "$SRC/$n" ]; then echo "ok      $n"; continue; fi
        [ "$FORCE" = 1 ] || { echo "skip    $n (link points elsewhere)"; continue; }
        rm -f "$target"
      elif [ -e "$target" ]; then
        [ "$FORCE" = 1 ] || { echo "skip    $n (already exists)"; continue; }
        echo "refuse  $n (real directory, remove it yourself)" >&2; continue
      fi
      if [ "$MODE" = copy ]; then cp -R "$SRC/$n" "$target"; echo "copied  $n";
      else ln -s "$SRC/$n" "$target"; echo "linked  $n"; fi
    done
    echo
    echo "Done. Open a new DSH session; skills are invoked as /<name>."
    ;;
esac
