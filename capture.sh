#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project.}"
case "$(cd "$CAPTURE_DIR" 2>/dev/null && pwd || true)" in
  "$(pwd)"|"$(pwd)"/*) echo 'CAPTURE_DIR must be outside the project source.' >&2; exit 1 ;;
esac
/usr/bin/time -p env CAPTURE_STRICT=1 CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-#start}" node "${RUNTIME_DIR:?}/scripts/default-capture.mjs"
