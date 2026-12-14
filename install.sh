#!/usr/bin/env bash
# Install pstack skills into a DSH skills directory.
# Usage: ./install.sh [--dest DIR] [--copy] [--list] [--uninstall] [--force]
# Default destination: $DSH_HOME/skills (falling back to ~/.dsh/skills).
# --copy marks copies with .pstack-owned so --uninstall removes only its own copies.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/skills"
DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
DEST="$DSH_HOME/skills"
MODE="link"
ACTION="install"
FORCE=0
MARKER=".pstack-owned"

while [ $# -gt 0 ]; do
  case "$1" in
    --dest) [ $# -ge 2 ] || { echo "error: --dest needs a directory" >&2; exit 2; }; DEST="$2"; shift 2 ;;
    --copy) MODE="copy"; shift ;;
    --list) ACTION="list"; shift ;;
    --uninstall) ACTION="uninstall"; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

skills() { find "$SRC" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort; }

state_of() {
  local n="$1" target="$DEST/$1"
  if [ -L "$target" ]; then
    if [ "$(readlink "$target")" = "$SRC/$n" ]; then printf 'linked'; else printf 'foreign-link'; fi
  elif [ -d "$target" ]; then
    if [ -f "$target/$MARKER" ]; then printf 'copied'; else printf 'foreign-dir'; fi
  elif [ -e "$target" ]; then printf 'foreign'
  else printf 'missing'; fi
}

case "$ACTION" in
  list)
    echo "source: $SRC"
    echo "dest:   $DEST"
    while read -r n; do printf '  %-40s %s\n' "$n" "$(state_of "$n")"; done < <(skills)
    ;;
  uninstall)
    while read -r n; do
      target="$DEST/$n"
      case "$(state_of "$n")" in
        linked) rm -f "$target"; echo "unlinked $target" ;;
        copied) rm -rf "$target"; echo "removed  $target" ;;
        foreign-dir|foreign-link|foreign) echo "skip     $target (not managed by pstack)" >&2 ;;
      esac
    done < <(skills)
    ;;
  install)
    mkdir -p "$DEST"
    rc=0
    while read -r n; do
      target="$DEST/$n"
      case "$(state_of "$n")" in
        linked)
          if [ "$MODE" = copy ]; then
            if [ "$FORCE" = 1 ]; then rm -f "$target"; else echo "skip    $n (already linked; rerun with --force to replace)"; continue; fi
          else echo "ok      $n"; continue; fi ;;
        copied)
          if [ "$MODE" = link ]; then
            if [ "$FORCE" = 1 ]; then rm -rf "$target"; else echo "skip    $n (already copied; rerun with --force to replace)"; continue; fi
          else rm -rf "$target"; fi ;;
        foreign-dir)
          echo "skip    $n (real directory not managed by pstack: $target)" >&2; rc=1; continue ;;
        foreign-link|foreign)
          if [ "$FORCE" = 1 ] && [ -L "$target" ]; then rm -f "$target";
          else echo "skip    $n ($target exists and is not managed by pstack)" >&2; rc=1; continue; fi ;;
        missing) ;;
      esac
      if [ "$MODE" = copy ]; then
        cp -R "$SRC/$n" "$target"
        : > "$target/$MARKER"
        echo "copied  $n"
      else
        ln -s "$SRC/$n" "$target"
        echo "linked  $n"
      fi
    done < <(skills)
    if [ "$rc" -ne 0 ]; then
      echo >&2
      echo "Finished with skipped entries; resolve the paths shown above and rerun." >&2
      exit "$rc"
    fi
    echo
    echo "Done. Open a new DSH session; skills are invoked as /<name>."
    ;;
esac
