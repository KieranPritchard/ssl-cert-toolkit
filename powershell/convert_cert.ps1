# Outputs the available modes
Write-Host "(1) detect"
Write-Host "(2) der-to-pem"
Write-Host "(3) pem-to-der"
Write-Host "(4) pem-to-pfx"
Write-Host "(5) pfx-to-pem"

# Checks that an output path has an existing parent directory
function Test-OutputFilePath {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return $false
    }

    $parentPath = Split-Path -Parent $Path
    if ([string]::IsNullOrWhiteSpace($parentPath)) {
        $parentPath = "."
    }

    (Test-Path -LiteralPath $parentPath -PathType Container) -and
        (-not (Test-Path -LiteralPath $Path -PathType Container))
}

# Loops until a valid mode is selected
while ($true) {
    $mode = Read-Host -Prompt "Please select your mode"
    if ($mode -in @("1", "2", "3", "4", "5")) {
        break
    }

    Write-Host "Please select a mode from 1 to 5." -ForegroundColor Yellow
}

# Runs the detect mode
if ($mode -eq "1") {
    $file = Read-Host -Prompt "Please enter your file path"

    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    if (Select-String -Quiet -LiteralPath $file -Pattern "-----BEGIN ") {
        Write-Output "Likely PEM (ASCII header found)"
    }
    else {
        Write-Output "Likely DER or binary format (no -----BEGIN header)"
    }
}

# Runs the DER-to-PEM conversion
if ($mode -eq "2") {
    $file = Read-Host -Prompt "Please enter your DER certificate path"
    $out = Read-Host -Prompt "Please enter your output PEM path"

    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    if (-not (Test-OutputFilePath -Path $out)) {
        Write-Error "Error: output path must have an existing parent directory: $out"
        exit 1
    }

    openssl x509 -inform der -in $file -out $out
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    Write-Output "Wrote PEM to $out"
}

# Runs the PEM-to-DER conversion
if ($mode -eq "3") {
    $file = Read-Host -Prompt "Please enter your PEM certificate path"
    $out = Read-Host -Prompt "Please enter your output DER path"

    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    if (-not (Test-OutputFilePath -Path $out)) {
        Write-Error "Error: output path must have an existing parent directory: $out"
        exit 1
    }

    openssl x509 -outform der -in $file -out $out
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    Write-Output "Wrote DER to $out"
}

# Runs the PEM-to-PFX conversion
if ($mode -eq "4") {
    $out = Read-Host -Prompt "Please enter your output PFX path"
    $key = Read-Host -Prompt "Please enter your key file"
    $cert = Read-Host -Prompt "Please enter your certificate file"
    $ca = Read-Host -Prompt "Please enter your CA bundle path (leave blank if none)"

    if (-not (Test-OutputFilePath -Path $out)) {
        Write-Error "Error: output path must have an existing parent directory: $out"
        exit 1
    }

    if (-not (Test-Path -LiteralPath $key -PathType Leaf)) {
        Write-Error "Error: key file not found: $key"
        exit 1
    }

    if (-not (Test-Path -LiteralPath $cert -PathType Leaf)) {
        Write-Error "Error: certificate file not found: $cert"
        exit 1
    }

    if ($ca -and -not (Test-Path -LiteralPath $ca -PathType Leaf)) {
        Write-Error "Error: CA bundle not found: $ca"
        exit 1
    }

    if ($ca) {
        openssl pkcs12 -export -out $out -inkey $key -in $cert -certfile $ca
    }
    else {
        openssl pkcs12 -export -out $out -inkey $key -in $cert
    }

    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    Write-Output "Wrote PKCS#12 bundle to $out"
}

# Runs the PFX-to-PEM conversion
if ($mode -eq "5") {
    $in = Read-Host -Prompt "Please enter your PFX file path"
    $out = Read-Host -Prompt "Please enter your output PEM path"
    $extra = Read-Host -Prompt "Enter --encrypted to encrypt the private key in the PEM output (leave blank for unencrypted)"

    if (-not (Test-Path -LiteralPath $in -PathType Leaf)) {
        Write-Error "Error: file not found: $in"
        exit 1
    }

    if (-not (Test-OutputFilePath -Path $out)) {
        Write-Error "Error: output path must have an existing parent directory: $out"
        exit 1
    }

    if ($extra -eq "--encrypted") {
        openssl pkcs12 -in $in -out $out
    }
    else {
        openssl pkcs12 -in $in -out $out -nodes
    }

    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    Write-Output "Wrote PEM to $out"
}
