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

# Loops until a valid URL is entered
while ($true) {
    # Enters the url
    $url = Read-Host -Prompt "Enter the target server"

    # Tests the url
    if (Test-WebUrl -Url $url) {
        break
    }

    Write-Host "Please enter a valid HTTPS URL." -ForegroundColor Yellow
}

# Parses the validated URL
$targetUri = [System.Uri]$url

# Creates a new TCP object
$tcp = [System.Net.Sockets.TcpClient]::new()
$ssl = $null

# Starts an error handling block
try {
    # Connects to the host
    $tcp.Connect($targetUri.DnsSafeHost, $targetUri.Port)

    # Creates an SSL object
    $ssl = [System.Net.Security.SslStream]::new($tcp.GetStream())
    
    # Authenticates the client
    $ssl.AuthenticateAsClient($targetUri.DnsSafeHost)

    # Validates the cert
    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
        $ssl.RemoteCertificate
    )

    # Pipes the cert into an object
    $cert | Select-Object Subject, Issuer, NotBefore, NotAfter, Thumbprint
}
finally {
    # Releases the connection resources
    if ($null -ne $ssl) { $ssl.Dispose() }
    $tcp.Dispose()
}
