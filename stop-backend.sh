#!/usr/bin/env bash
set -euo pipefail

docker rm -f mitproxy-backend >/dev/null 2>&1 || true
docker rm -f test-backend >/dev/null 2>&1 || true
