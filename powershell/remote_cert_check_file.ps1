# Function to validate HTTPS URLs
function Test-WebUrl {
    # Defines the parameters
    param([string]$Url)

    # Stores the url
    $uri = $null
    
    # Tries to validate it
    [System.Uri]::TryCreate(
        $Url,
        [System.UriKind]::Absolute,
        [ref]$uri
    ) -and $uri.Scheme -eq 'https' -and -not [string]::IsNullOrWhiteSpace($uri.Host)
}

# Loops untile a valid file path is entered
while ($true) {
    # Stores the path
    $path = Read-Host -Prompt "Please enter the file path of the target file: "

    # Checks if the path points to a file
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        break
    }

     Write-Host "Please enter a valid file path." -ForegroundColor Yellow
}