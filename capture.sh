#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"

if [[ "$CAPTURE_DIR" != /* ]]; then
  echo 'CAPTURE_DIR must be an absolute path outside the project.' >&2
  exit 1
fi
case "$(/usr/bin/time -p realpath -m "$CAPTURE_DIR")/" in
  "$PROJECT_DIR/"*) echo 'Capture evidence must be outside the project directory.' >&2; exit 1 ;;
esac
[[ -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]] || { echo "Missing capture runtime: $RUNTIME_DIR/scripts/default-capture.mjs" >&2; exit 1; }

export CAPTURE_STRICT=1
printf 'Capture target: %s\nEvidence directory: %s\n' "$CAPTURE_URL" "$CAPTURE_DIR"
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
