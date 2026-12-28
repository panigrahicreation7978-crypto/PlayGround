#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an output directory outside the project}"
case "$(cd "$(dirname "$CAPTURE_DIR")" 2>/dev/null && pwd)/$(basename "$CAPTURE_DIR")" in
  "$PROJECT_DIR"|"$PROJECT_DIR"/*) echo 'CAPTURE_DIR must be outside the project directory.' >&2; exit 1 ;;
esac
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"

/usr/bin/time -p node "$OPENCODE_WEB_DIR/capture-runner.cjs" "$CAPTURE_URL" "$CAPTURE_DIR"
