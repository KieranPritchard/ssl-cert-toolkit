# Allows the user enter the mode to be used
$mode = Read-Host "Mode (local or remote)"

# Checks if a correct name
if ($mode -eq "local") {
    # Allows the users to enter their data
    $cert = Read-Host "Certificate path"
    $intermediate = Read-Host "Intermediate path (leave blank if none)"

    # Checks if there is not a cert
    if (-not (Test-Path $cert)) { Write-Host "Cert not found"; exit 1 }

    # Checks for an intermeident
    if ($intermediate) {
        if (-not (Test-Path $intermediate)) { Write-Host "Intermediate not found"; exit 1 }
        openssl verify -untrusted $intermediate $cert
    }
    else {
        openssl verify $cert
    }
}
elseif ($mode -eq "remote") {
    # Reads in the domain and port
    $domain = Read-Host "Domain"
    $port = Read-Host "Port (default 443)"
    
    # Validates the port
    if (-not $port) { $port = 443 }

    # Runs ssl
    "" | openssl s_client -connect "${domain}:${port}" -servername $domain -showcerts
}
else {
    Write-Host "Unknown mode: $mode"
    exit 1
}
