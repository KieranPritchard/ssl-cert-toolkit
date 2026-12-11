#!/usr/bin/env bash

# Sets the error handling
set -euo pipefail

# Function to define useage
usage() {
  echo "Usage: $0 <certificate.crt> [intermediate.crt] [expected-hostname]" >&2
  exit 1
}

# Checks the commands
[[ $# -lt 1 || $# -gt 3 ]] && usage

# Sets the variables
cert="$1"
intermediate="${2:-}"
hostname="${3:-}"

# Checks if there is a cert
[[ -f "$cert" ]] || { echo "Error: certificate not found: $cert" >&2; exit 1; }
if [[ -n "$intermediate" ]]; then
  [[ -f "$intermediate" ]] || { echo "Error: intermediate not found: $intermediate" >&2; exit 1; }
fi

# Outputs dates 
echo "=== Dates ==="
openssl x509 -in "$cert" -noout -dates
if openssl x509 -in "$cert" -noout -checkend 0 >/dev/null 2>&1; then
  echo "Expiration status: VALID (not expired)"
else
  echo "Expiration status: EXPIRED"
fi

# Showa names
echo ""
echo "=== Subject Alternative Names (SAN) ==="
openssl x509 -in "$cert" -noout -ext subjectAltName 2>/dev/null || echo "No subjectAltName extension found"

# Host name handling
if [[ -n "$hostname" ]]; then
  echo ""
  echo "=== Hostname Check ($hostname) ==="
  if [[ -n "$intermediate" ]]; then
    openssl verify -untrusted "$intermediate" -verify_hostname "$hostname" "$cert" || true
  else
    openssl verify -verify_hostname "$hostname" "$cert" || true
  fi
fi

# Chain verification
echo ""
echo "=== Chain Verification ==="
if [[ -n "$intermediate" ]]; then
  openssl verify -untrusted "$intermediate" "$cert" || true
else
  openssl verify "$cert" || true
fi

exit 0
