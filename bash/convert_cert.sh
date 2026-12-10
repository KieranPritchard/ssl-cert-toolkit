#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ssl-convert.sh detect <file>
  ssl-convert.sh der-to-pem <in.der> <out.pem>
  ssl-convert.sh pem-to-der <in.pem> <out.der>
  ssl-convert.sh pem-to-pfx <out.pfx> <privatekey.key> <cert.crt> [ca-bundle.crt]
  ssl-convert.sh pfx-to-pem <in.pfx> <out.pem> [--encrypted]
EOF
  exit 1
}

[[ $# -lt 2 ]] && usage

cmd="$1"
case "$cmd" in
  detect)
    file="$2"
    [[ -f "$file" ]] || { echo "Error: file not found: $file" >&2; exit 1; }
    if grep -q -- "-----BEGIN " "$file" 2>/dev/null; then
      echo "Likely PEM (ASCII header found)"
    else
      echo "Likely DER or binary format (no -----BEGIN header)"
    fi
    ;;

  der-to-pem)
    [[ $# -eq 3 ]] || usage
    openssl x509 -inform der -in "$2" -out "$3"
    echo "Wrote PEM to $3"
    ;;

  pem-to-der)
    [[ $# -eq 3 ]] || usage
    openssl x509 -outform der -in "$2" -out "$3"
    echo "Wrote DER to $3"
    ;;

  pem-to-pfx)
    [[ $# -eq 4 || $# -eq 5 ]] || usage
    out_pfx="$2"
    key="$3"
    cert="$4"
    ca="${5:-}"
    if [[ -n "$ca" ]]; then
      openssl pkcs12 -export -out "$out_pfx" -inkey "$key" -in "$cert" -certfile "$ca"
    else
      openssl pkcs12 -export -out "$out_pfx" -inkey "$key" -in "$cert"
    fi
    echo "Wrote PKCS#12 bundle to $out_pfx"
    ;;

  pfx-to-pem)
    [[ $# -eq 3 || $# -eq 4 ]] || usage
    in_pfx="$2"
    out_pem="$3"
    extra="${4:-}"
    if [[ "$extra" == "--encrypted" ]]; then
      openssl pkcs12 -in "$in_pfx" -out "$out_pem"
    else
      openssl pkcs12 -in "$in_pfx" -out "$out_pem" -nodes
    fi
    echo "Wrote PEM to $out_pem"
    ;;

  *)
    usage
    ;;
esac
