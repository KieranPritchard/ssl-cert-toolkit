# Allows the user to enter the certificate details
$cert = Read-Host -Prompt "Please enter your certificate path"
$intermediate = Read-Host -Prompt "Please enter your intermediate path (leave blank if none)"
$hostname = Read-Host -Prompt "Please enter the expected hostname (leave blank if none)"

# Checks for the certificate
if (-not (Test-Path -LiteralPath $cert -PathType Leaf)) {
    Write-Error "Error: certificate not found: $cert"
    exit 1
}

# Checks for the intermediate certificate
if ($intermediate -and -not (Test-Path -LiteralPath $intermediate -PathType Leaf)) {
    Write-Error "Error: intermediate not found: $intermediate"
    exit 1
}

# Outputs certificate dates
Write-Output "=== Dates ==="
openssl x509 -in $cert -noout -dates
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

openssl x509 -in $cert -noout -checkend 0 > $null 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Output "Expiration status: VALID (not expired)"
}
else {
    Write-Output "Expiration status: EXPIRED"
}

# Shows subject alternative names
Write-Output ""
Write-Output "=== Subject Alternative Names (SAN) ==="
$san = openssl x509 -in $cert -noout -ext subjectAltName 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Output $san
}
else {
    Write-Output "No subjectAltName extension found"
}

# Checks the hostname when provided
$verificationFailed = $false
if ($hostname) {
    Write-Output ""
    Write-Output "=== Hostname Check ($hostname) ==="
    if ($intermediate) {
        openssl verify -untrusted $intermediate -verify_hostname $hostname $cert
    }
    else {
        openssl verify -verify_hostname $hostname $cert
    }

    if ($LASTEXITCODE -ne 0) {
        $verificationFailed = $true
    }
}

# Verifies the certificate chain
Write-Output ""
Write-Output "=== Chain Verification ==="
if ($intermediate) {
    openssl verify -untrusted $intermediate $cert
}
else {
    openssl verify $cert
}

if ($LASTEXITCODE -ne 0) {
    $verificationFailed = $true
}

if ($verificationFailed) {
    exit 1
}

exit 0