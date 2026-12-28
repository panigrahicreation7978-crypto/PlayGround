#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The runtime capture runner opens CAPTURE_URL exactly, waits for visible content and loaded fonts,
# captures desktop/mobile PNGs, and closes its own Chromium process on success or failure.
/usr/bin/time -p env CAPTURE_STRICT=1 CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-canvas}" node "$RUNTIME_DIR/scripts/default-capture.mjs"
