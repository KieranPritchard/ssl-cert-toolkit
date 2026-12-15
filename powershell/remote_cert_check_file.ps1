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

# Loops until a valid file path is entered
while ($true) {
    # Stores the path
    $path = Read-Host -Prompt "Please enter the file path of the target file: "

    # Checks if the path points to a file
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        break
    }

    Write-Host "Please enter a valid file path." -ForegroundColor Yellow
}

# Stores the variables needed for the loop to work
$lineNumber = 0
$urlCount = 0
$hasErrors = $false

# Loops over each line in the file
foreach ($line in Get-Content -LiteralPath $path) {
    # Increates the line number
    $lineNumber++

    # Extracts the url
    $url = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($url)) {
        continue
    }

    # Increases the url count
    $urlCount++
    if (-not (Test-WebUrl -Url $url)) {
        Write-Error -ErrorAction Continue "Line $lineNumber is not a valid HTTPS URL: $url"
        $hasErrors = $true
        continue
    }

    # Parses the validated URL
    $targetUri = [System.Uri]$url

    # Creates a new TCP object
    $tcp = [System.Net.Sockets.TcpClient]::new()
    $ssl = $null

    try {
        # Connects to the host
        $tcp.Connect($targetUri.DnsSafeHost, $targetUri.Port)

        # Creates an SSL object
        $ssl = [System.Net.Security.SslStream]::new($tcp.GetStream())

        # Authenticates the client
        $ssl.AuthenticateAsClient($targetUri.DnsSafeHost)

        # Outputs the certificate details
        $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
            $ssl.RemoteCertificate
        )
        $cert | Select-Object `
            @{Name = 'URL'; Expression = { $url }}, `
            Subject, Issuer, NotBefore, NotAfter, Thumbprint
    }
    catch {
        Write-Error -ErrorAction Continue "Failed to check certificate for '$url': $($_.Exception.Message)"
        $hasErrors = $true
    }
    finally {
        # Releases the connection resources
        if ($null -ne $ssl) { $ssl.Dispose() }
        $tcp.Dispose()
    }
}

if ($urlCount -eq 0) {
    Write-Error -ErrorAction Continue "No HTTPS URLs found in: $path"
    exit 1
}

if ($hasErrors) {
    exit 1
}

exit 0