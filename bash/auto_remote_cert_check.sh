#!/usr/bin/env bash

# Sets up error handling
set -euo pipefail

usage() {
    echo "Usage: $0 <remote_server>" >&2
    exit 1
}

# Defines the usage of the program
if [ "$#" -ne 1 ]; then
    usage
fi

# Stores the remote server
REMOTE_SERVER=$1

# Stores the chain file
mkdir -p ./certs
CHAIN_FILE="./certs/${REMOTE_SERVER}-chain.pem"

# Fetch the full certificate chain and extract the leaf certificate
openssl s_client -showcerts -servername "$REMOTE_SERVER" -connect "$REMOTE_SERVER:443" </dev/null 2>/dev/null > "$CHAIN_FILE"

# Builds the leaf cert
LEAF_CERT=$(awk '
  /-----BEGIN CERTIFICATE-----/ { in_cert=1; cert=""; }
  in_cert { cert = cert $0 ORS; }
  /-----END CERTIFICATE-----/ {
    print cert;
    exit;
  }
' "$CHAIN_FILE")

# Checks if there are not certs
if [ -z "$LEAF_CERT" ]; then
    echo "Failed to retrieve certificate from $REMOTE_SERVER:443" >&2
    exit 1
fi

# Extract expiration string and convert to Unix epoch seconds
NOT_AFTER=$(openssl x509 -noout -enddate <<< "$LEAF_CERT" | sed 's/^notAfter=//')
EXPIRY_EPOCH=$(date -u -d "$NOT_AFTER" +%s 2>/dev/null || date -j -f "%b %d %T %Y %Z" "$NOT_AFTER" +%s)
TODAY_EPOCH=$(date -u +%s)

# Outputs certfificate
echo "Certificate expires: $NOT_AFTER"

# Checks if the cert has expiered
if (( TODAY_EPOCH >= EXPIRY_EPOCH )); then
    echo "Certificate has expired or expires today."
    exit 1
else
    echo "Certificate is still valid."
    exit 0
fi
