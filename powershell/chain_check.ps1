# Allows the user to enter the mode to be used
$mode = Read-Host -Prompt "Mode (local or remote)"

# Checks the selected mode
if ($mode -eq "local") {
    # Allows the user to enter the certificate paths
    $cert = Read-Host -Prompt "Certificate path"
    $intermediate = Read-Host -Prompt "Intermediate path (leave blank if none)"

    # Checks for the certificate
    if (-not (Test-Path -LiteralPath $cert -PathType Leaf)) {
        Write-Error "Error: certificate not found: $cert"
        exit 1
    }

    # Checks for the intermediate certificate
    if ($intermediate) {
        if (-not (Test-Path -LiteralPath $intermediate -PathType Leaf)) {
            Write-Error "Error: intermediate not found: $intermediate"
            exit 1
        }

        openssl verify -untrusted $intermediate $cert
        exit $LASTEXITCODE
    }
    else {
        openssl verify $cert
        exit $LASTEXITCODE
    }
}
elseif ($mode -eq "remote") {
    # Reads in the domain and port
    $domain = Read-Host -Prompt "Domain"
    $portInput = Read-Host -Prompt "Port (default 443)"

    if ([string]::IsNullOrWhiteSpace($domain)) {
        Write-Error "Error: domain cannot be empty"
        exit 1
    }

    # Validates the port
    $port = 443
    if (-not [string]::IsNullOrWhiteSpace($portInput)) {
        $parsedPort = 0
        if (-not [int]::TryParse($portInput, [ref]$parsedPort) -or $parsedPort -lt 1 -or $parsedPort -gt 65535) {
            Write-Error "Error: port must be a number between 1 and 65535"
            exit 1
        }
        $port = $parsedPort
    }

    # Displays the remote certificate chain
    "" | openssl s_client -connect "${domain}:${port}" -servername $domain -showcerts
    exit $LASTEXITCODE
}
else {
    Write-Error "Unknown mode: $mode"
    exit 1
}
