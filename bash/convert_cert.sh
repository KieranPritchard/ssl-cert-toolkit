#!/usr/bin/env bash

# Sets up error handling
set -euo pipefail

usage() {
    echo "Usage: " >&2
    echo "ssl-convert.sh detect <file>" >&2
    echo "ssl-convert.sh der-to-pem <in.der> <out.pem>" >&2
    echo "ssl-convert.sh pem-to-der <in.pem> <out.der>" >&2
    echo "ssl-convert.sh pem-to-pfx <out.pfx> <privatekey.key> <cert.crt> [ca-bundle.crt]" >&2
    echo "ssl-convert.sh pfx-to-pem <in.pfx> <out.pem> [--encrypted]" >&2
    exit 1
}

# Checks if the commands provided were correct
if [[ $# -lt 2 ]]; then
    usage
fi

# Stores the command
CMD="$1"

# Checks if the mode is detect
if [[ "$CMD" == "detect" ]]; then
    [[ $# -eq 2 ]] || usage

    # Stores the file
    file="$2"
    
    # Checks for a file
    [[ -f "$file" ]] || { echo "Error: file not found: $file" >&2; exit 1; }
    
    # Checks the type of the key
    if grep -q -- "-----BEGIN " "$file" 2>/dev/null; then
      echo "Likely PEM (ASCII header found)"
    else
      echo "Likely DER or binary format (no -----BEGIN header)"
    fi
fi

# Convertion scripts
if [[ "$CMD" == "der-to-pem" ]]; then
    [[ $# -eq 3 ]] || { echo "Please provide an output" >&2; exit 1; }
    openssl x509 -inform der -in "$2" -out "$3"
    echo "Wrote PEM to $3"
fi

if [[ "$CMD" == "pem-to-der" ]]; then
    [[ $# -eq 3 ]] || { echo "Please provide an output" >&2; exit 1; }
    openssl x509 -outform der -in "$2" -out "$3"
    echo "Wrote DER to $3"
fi

if [[ "$CMD" == "pem-to-pfx" ]]; then
    # Checks if the command is provided
    [[ $# -eq 4 || $# -eq 5 ]] || usage
    
    # Stores the variable
    out_pfx="$2"
    key="$3"
    cert="$4"
    ca="${5:-}"

    # Runs the conversion
    if [[ -n "$ca" ]]; then
      openssl pkcs12 -export -out "$out_pfx" -inkey "$key" -in "$cert" -certfile "$ca"
    else
      openssl pkcs12 -export -out "$out_pfx" -inkey "$key" -in "$cert"
    fi
    echo "Wrote PKCS#12 bundle to $out_pfx"
fi

if [[ "$CMD" == "pfx-to-pem" ]]; then
    # Checks if amount of arguements
    [[ $# -eq 3 || $# -eq 4 ]] || usage
    
    # Stores the arguements
    in_pfx="$2"
    out_pem="$3"
    extra="${4:-}"

    # Runs the command
    if [[ "$extra" == "--encrypted" ]]; then
      openssl pkcs12 -in "$in_pfx" -out "$out_pem"
    else
      openssl pkcs12 -in "$in_pfx" -out "$out_pem" -nodes
    fi
    echo "Wrote PEM to $out_pem"
fi

if [[ "$CMD" != "detect" && "$CMD" != "der-to-pem" && "$CMD" != "pem-to-der" && "$CMD" != "pem-to-pfx" && "$CMD" != "pfx-to-pem" ]]; then
    echo "Error: unknown command: $CMD" >&2
    usage
fi

exit 0