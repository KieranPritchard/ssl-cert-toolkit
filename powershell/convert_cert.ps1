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