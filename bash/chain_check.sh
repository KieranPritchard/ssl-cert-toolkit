#!/usr/bin/env bash

# Sets up error handling
set -euo pipefail

usage() {
    echo "Usage: " >&2
    echo "ssl-chain-check.sh local <cert.crt> [intermediate.crt]" >&2
    echo "ssl-chain-check.sh remote <domain> [port]" >&2
    exit 1
}

# Checks if the correct arguements
if [[ $# -lt 2 ]]; then
    usage
fi

# Stores the mode used.
MODE="$1"

if [[ "$MODE" == "local" ]]; then
    [[ $# -eq 2 || $# -eq 3 ]] || usage

    # Stores the cert
    cert="$2"
    intermediate="${3:-}"

    # Checks if the cert was provided
    [[ -f "$cert" ]] || { echo "Error: certificate not found: $cert" >&2; exit 1; }
    if [[ -n "$intermediate" ]]; then
        [[ -f "$intermediate" ]] || { echo "Error: intermediate not found: $intermediate" >&2; exit 1; }
        if openssl verify -untrusted "$intermediate" "$cert"; then
            exit 0
        else
            status=$?
            exit "$status"
        fi
    else
        if openssl verify "$cert"; then
            exit 0
        else
            status=$?
            exit "$status"
        fi
    fi
fi

if [[ "$MODE" == "remote" ]]; then
    [[ $# -eq 2 || $# -eq 3 ]] || usage

    # Stores the domain and port
    domain="$2"
    port="${3:-443}"

    # Close stdin so s_client exits immediately after handshake and chain output
    openssl s_client -connect "${domain}:${port}" -servername "$domain" -showcerts </dev/null
    exit 0
fi

echo "Error: unknown mode: $MODE" >&2
usage