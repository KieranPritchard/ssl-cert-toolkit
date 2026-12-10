#!/usr/bin/env bash

# Sets up error handling
set -euo pipefail

# Function to show how to use the script
usage() {
  cat <<'EOF'
Usage:
  ssl-chain-check.sh local <cert.crt> [intermediate.crt]
  ssl-chain-check.sh remote <domain> [port]
EOF
  exit 1
}

# Checks if the correct arguements
[[ $# -lt 2 ]] && usage

# Stores the mode used.
mode="$1"

# Switches to different functionality based on mode selected
case "$mode" in
  local)
    # Stores the cert
    cert="$2"
    intermediate="${3:-}"

    # Checks if the cert was provided
    [[ -f "$cert" ]] || { echo "Error: certificate not found: $cert" >&2; exit 1; }

    # Checks the intermite and verifys ever way
    if [[ -n "$intermediate" ]]; then
      [[ -f "$intermediate" ]] || { echo "Error: intermediate not found: $intermediate" >&2; exit 1; }
      openssl verify -untrusted "$intermediate" "$cert"
    else
      openssl verify "$cert"
    fi
    ;;

  remote)
    # Stores the domain and port
    domain="$2"
    port="${3:-443}"
    
    # Close stdin so s_client exits immediately after handshake and chain output
    openssl s_client -connect "${domain}:${port}" -servername "$domain" -showcerts </dev/null
    ;;

  *)
    usage
    ;;
esac
