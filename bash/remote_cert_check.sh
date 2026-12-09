#!/usr/bin/env bash

# Sets up error catching
set -euo pipefail

# Checks if the correct number of arguments were provided
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <remote_server>"
    exit 1
fi

# Stores the arguements in variables
REMOTE_SERVER=$1

# Extracts the information about the cert
CERT=$(openssl s_client -servername "$REMOTE_SERVER" -connect "$REMOTE_SERVER:443" </dev/null 2>/dev/null)

# Formats ready for output
SERIAL=$(openssl x509 -noout -serial <<< "$CERT" | sed 's/^serial=//')
NOT_AFTER=$(openssl x509 -noout -enddate <<< "$CERT" | sed 's/^notAfter=//')
ISSUER=$(openssl x509 -noout -issuer <<< "$CERT" | sed 's/^issuer=//')
SANS=$(openssl x509 -noout -ext subjectAltName <<< "$CERT" | tr -d '\n' | sed 's/^X509v3 Subject Alternative Name:[[:space:]]*//')
FP_SHA256=$(openssl x509 -noout -fingerprint -sha256 <<< "$CERT" | sed 's/^.*Fingerprint=//')

# Ouputs the data in the terminal
printf "Server: %s\nSerial: %s\nExpires: %s\nSANs: %s\nIssuer: %s\nSHA256: %s\n" \
  "$REMOTE_SERVER" "$SERIAL" "$NOT_AFTER" "$SANS" "$ISSUER" "$FP_SHA256"

# Saves the data
mkdir -p ./certs
echo | openssl s_client -showcerts -servername "$REMOTE_SERVER" -connect "$REMOTE_SERVER":443 2>/dev/null > "./certs/${REMOTE_SERVER}-chain.pem"