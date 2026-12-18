#!/usr/bin/env bash

# Sets up error catching
set -euo pipefail

usage() {
    echo "Usage: $0 <remote_server>" >&2
    exit 1
}

# Checks if the correct number of arguments were provided
if [ "$#" -ne 1 ]; then
    usage
fi

# Stores the arguments in variables
REMOTE_SERVER=$1

# Creates the output directory and saves the full certificate chain
mkdir -p ./certs
CHAIN_FILE="./certs/${REMOTE_SERVER}-chain.pem"
openssl s_client -showcerts -servername "$REMOTE_SERVER" -connect "$REMOTE_SERVER:443" </dev/null 2>/dev/null > "$CHAIN_FILE"

# Extracts the leaf certificate from the chain
LEAF_CERT=$(awk '
  /-----BEGIN CERTIFICATE-----/ { in_cert=1; cert=""; }
  in_cert { cert = cert $0 ORS; }
  /-----END CERTIFICATE-----/ {
    print cert;
    exit;
  }
' "$CHAIN_FILE")

# Verifies that a certificate was successfully retrieved
if [ -z "$LEAF_CERT" ]; then
    echo "Failed to retrieve certificate from $REMOTE_SERVER:443" >&2
    exit 1
fi

# Formats certificate fields ready for output
SERIAL=$(openssl x509 -noout -serial <<< "$LEAF_CERT" | sed 's/^serial=//')
NOT_AFTER=$(openssl x509 -noout -enddate <<< "$LEAF_CERT" | sed 's/^notAfter=//')
ISSUER=$(openssl x509 -noout -issuer <<< "$LEAF_CERT" | sed 's/^issuer=//')
if SANS=$(openssl x509 -noout -ext subjectAltName <<< "$LEAF_CERT" 2>/dev/null \
  | awk 'NR==2 { gsub(/^[[:space:]]+/, ""); print }'); then
  if [ -z "$SANS" ]; then
    SANS="No subjectAltName extension found"
  fi
else
  SANS="No subjectAltName extension found"
fi
FP_SHA256=$(openssl x509 -noout -fingerprint -sha256 <<< "$LEAF_CERT" | sed 's/^.*Fingerprint=//')

# Outputs the data in the terminal
printf "Server: %s\nSerial: %s\nExpires: %s\nSANs: %s\nIssuer: %s\nSHA256: %s\n" \
  "$REMOTE_SERVER" "$SERIAL" "$NOT_AFTER" "$SANS" "$ISSUER" "$FP_SHA256"

exit 0
