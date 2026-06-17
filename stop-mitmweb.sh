#!/usr/bin/env bash
set -euo pipefail

# Stop mitmweb instances for this reverse proxy target.
pkill -f 'mitmweb.*--mode reverse:http://127.0.0.1:8080' >/dev/null 2>&1 || true
echo "Stopped mitmweb reverse proxy processes (if any)."
