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

# Extracts the information
echo | openssl s_client -servername $REMOTE_SERVER -connect $REMOTE_SERVER:443 2>/dev/null | openssl x509 -noout -text