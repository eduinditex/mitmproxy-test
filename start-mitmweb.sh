#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MITM_ROOT="$ROOT_DIR/.local-mitmproxy/local"
MITM_BIN="${MITM_BIN:-$(command -v mitmweb || true)}"
MITM_PYTHONPATH="$MITM_ROOT/lib/python3.13/dist-packages"
LISTEN_HOST="${MITM_LISTEN_HOST:-127.0.0.1}"
LISTEN_PORT="${MITM_LISTEN_PORT:-8081}"
WEB_HOST="${MITM_WEB_HOST:-127.0.0.1}"
WEB_PORT="${MITM_WEB_PORT:-8082}"
ADDON_SCRIPT="${MITM_ADDON_SCRIPT:-}"

if [[ -z "$MITM_BIN" || ! -x "$MITM_BIN" ]]; then
    if [[ -x "$MITM_ROOT/bin/mitmweb" ]]; then
        MITM_BIN="$MITM_ROOT/bin/mitmweb"
    else
        echo "mitmweb is not installed. Install it with one of these options:"
        echo "brew install mitmproxy"
        echo "python3 -m pip install --prefix $ROOT_DIR/.local-mitmproxy mitmproxy"
        exit 1
    fi
fi

echo "Starting mitmweb reverse proxy:"
echo "  backend: http://127.0.0.1:8080"
echo "  proxy:   http://$LISTEN_HOST:$LISTEN_PORT"
echo "  web ui:  http://$WEB_HOST:$WEB_PORT"
if [[ -n "$ADDON_SCRIPT" ]]; then
    echo "  addon:   $ADDON_SCRIPT"
fi
echo ""
echo "If startup fails because the port is already in use:"
echo "  1. Stop the previous proxy with ./stop-mitmweb.sh"
echo "  2. Or choose different ports, for example:"
echo "     MITM_LISTEN_PORT=8083 MITM_WEB_PORT=8084 ./start-mitmweb.sh"

MITM_ARGS=(
    --mode reverse:http://127.0.0.1:8080
    --listen-host "$LISTEN_HOST"
    --listen-port "$LISTEN_PORT"
    --web-host "$WEB_HOST"
    --web-port "$WEB_PORT"
)

if [[ -n "$ADDON_SCRIPT" ]]; then
    MITM_ARGS+=( -s "$ADDON_SCRIPT" )
fi
echo "Running: $MITM_BIN ${MITM_ARGS[*]}"
if [[ "$MITM_BIN" == "$MITM_ROOT"/* ]]; then
    exec env PYTHONPATH="$MITM_PYTHONPATH" \
        "$MITM_BIN" \
        "${MITM_ARGS[@]}"
else
    exec "$MITM_BIN" "${MITM_ARGS[@]}"
fi
