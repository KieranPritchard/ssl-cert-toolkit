# Outputs the information
Write-Host "(1) detect"
Write-Host "(2) der-to-pem"
Write-Host "(3) pem-to-der"
Write-Host "(4) pem-to-pfx"
Write-Host "(5) pfx-to-pem"

# While loop to iterate until a correct value is entered
while($true){
    # Reads in the mode
    $mode = Read-Host -Prompt "Please select your mode"

    # Checks if the input is valid
    if (($mode -eq 1) -or ($mode -eq 2) -or ($mode -eq 3) -or ($mode -eq 4) -or ($mode -eq 5)) {
        break
    }
}

# Runs the detect mode
if ($mode -eq 1) {
    # Allows the user to enter a file
    $file = Read-Host -Prompt "Please enter your file path"

    # Checks for a file
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks the type of the key
    if (Select-String -Quiet -LiteralPath $file -Pattern "-----BEGIN ") {
        Write-Output "Likely PEM (ASCII header found)"
    }
    else {
        Write-Output "Likely DER or binary format (no -----BEGIN header)"
    }
}

# Runs the conversion scripts
if ($mode -eq 2) {
    # Allows the user to enter a file and an output directory
    $file = Read-Host -Prompt "Please enter your file path"
    $out = Read-Host -Prompt "Please enter your output directory"

    # Checks for a file
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Runs the conversion
    openssl x509 -inform der -in $file -out $out
}

if ($mode -eq 3) {
    # Allows the user to enter a file and an output directory
    $file = Read-Host -Prompt "Please enter your file path"
    $out = Read-Host -Prompt "Please enter your output directory"

    # Checks for a file
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Runs the conversion
    openssl x509 -outform der -in $file -out $out
}

if ($mode -eq 4) {
    # Allows the user to enter a file and an output directory
    $file = Read-Host -Prompt "Please enter your file path"
    $out = Read-Host -Prompt "Please enter your output directory"
    $key = Read-Host -Prompt "Please enter your key file"
    $cert = Read-Host -Prompt "Please enter your cert file"
    $ca = Read-Host -Prompt "Please enter your cert file"

    # Checks for a file
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $key -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $cert -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    if (-ne ($ca)) {
        openssl pkcs12 -export -out $out -inkey $key -in $cert -certfile $ca
    } else {
        openssl pkcs12 -export -out $out -inkey $key -in $cert
    }

    Write-Host "Wrote PKCS#12 bundle to $out"
}

if ($mode -eq 5) {
    # Allows the user to enter a file and an output directory
    $in = Read-Host -Prompt "Please enter your file path"
    $out = Read-Host -Prompt "Please enter your output directory"
    $extra = Read-Host -Prompt "Please enter your extra"

    # Checks for a file
    if (-not (Test-Path -LiteralPath $in -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    # Checks for a correct file path
    if (-not (Test-Path -LiteralPath $out -PathType Leaf)) {
        Write-Error "Error: file not found: $file"
        exit 1
    }

    if ($extra -eq "--encrypted") {
        openssl pkcs12 -in $in -out $out
    } else {
        openssl pkcs12 -in $in -out $out -nodes
    }

    Write-Host "Wrote PEM to $out"
}