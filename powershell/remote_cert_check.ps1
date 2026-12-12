# Function to test web urls re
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
    ) -and $uri.Scheme -in 'http', 'https'
}

# Loops until a valid URL is entered
while ($true) {
    # Enters the url
    $url = Read-Host -Prompt "Enter the target server"

    # Tests the url
    Test-WebUrl $url
}

# Creates a new tcp object
$tcp = [System.Net.Sockets.TcpClient]::new()

# Starts an error handling block
try {
    # Connects to the host
    $tcp.Connect($url, 443)

    # Creates an ssl object 
    $ssl = [System.Net.Security.SslStream]::new($tcp.GetStream())
    
    # Authenticates the client
    $ssl.AuthenticateAsClient($hostName)

    # Validates the cert
    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
        $ssl.RemoteCertificate
    )

    # Pipes the cert into an object
    $cert | Select-Object Subject, Issuer, NotBefore, NotAfter, Thumbprint
}
finally {
    # Cleans the file
    if ($ssl) { $ssl.Dispose() }
    $tcp.Dispose()
}