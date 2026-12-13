#!/bin/sh
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
    cat <<EOF2
Builds the compiler of the playground on the documentation site: the front end and the JavaScript
backend (compiler/src/bin/playground.bn), compiled to one JavaScript file that runs in a browser or
under Node.js. \`node <out.js> <file.bn>\` prints the program compiled to JavaScript, or its errors,
as JSON.

Usage:
  scripts/playground.sh <out.js>

Environment:
  BURN  the burn command that compiles it (default: burn)
EOF2
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") usage >&2; exit 2 ;;
esac

OUT="$1"
cd "$ROOT"
"${BURN:-burn}" build --target js compiler/src/bin/playground.bn -o "$OUT" >/dev/null
