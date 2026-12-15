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
