# SSL Certificate Toolkit

![GitHub Created At](https://img.shields.io/github/created-at/KieranPritchard/SSL-Certificate-Toolkit) ![GitHub License](https://img.shields.io/github/license/KieranPritchard/SSL-Certificate-Toolkit) ![GitHub commit activity](https://img.shields.io/github/commit-activity/t/KieranPritchard/SSL-Certificate-Toolkit) ![GitHub last commit](https://img.shields.io/github/last-commit/KieranPritchard/SSL-Certificate-Toolkit) ![GitHub language count](https://img.shields.io/github/languages/count/KieranPritchard/SSL-Certificate-Toolkit) ![GitHub Repo stars](https://img.shields.io/github/stars/KieranPritchard/SSL-Certificate-Toolkit)

## Project Description

### Objective

To build a set of small tools for inspecting certificates, checking certificate chains, converting certificate formats and pulling certificate details from remote servers. I built the same kind of tooling in both Bash and PowerShell, so I could get comfortable with the checks you would actually run on a certificate in an IT support role, on either Linux/Mac or Windows.

### Features

- **Chain Checking:** Verifies a local certificate chain, or displays the chain a remote server sends back (port defaults to 443).
- **Format Conversion:** Detects if a file is PEM or DER and converts between DER, PEM and PKCS#12 (PFX).
- **Diagnostics:** Shows certificate dates and SANs, and can optionally check a hostname and the chain as well.
- **Remote Certificate Checks:** Pulls a remote certificate and prints the serial, expiry, SANs, issuer and SHA-256 fingerprint.
- **Expiry Reporting:** The `auto_remote_cert_check.sh` script reports whether a remote certificate is expired or expires today.
- **Bulk Checking:** The PowerShell `remote_cert_check_file.ps1` script reads a text file of HTTPS URLs and shows the certificate details for each one.

### Technology and Tools Used

- **Language:** Bash, PowerShell.
- **Framework/Library:** OpenSSL, .NET TLS APIs (used by the PowerShell remote checks).
- **Tools:** Git, VS Code.

### Challenges Faced

[Add the real challenge here. This is the one part I could not write for you, so replace this with the actual problem you hit and how you fixed it.]

### Outcome

The project gives me a working toolkit for the common certificate checks, written once in Bash and once in PowerShell. The scripts return a nonzero exit status when hostname or chain verification fails, so they can be used in other scripts too. It also helped me understand certificate formats, chains and SANs a lot better than just reading about them.

## How to Use the Project

**1. Clone The Repository:**

- Use git to clone the project.

**2. Check The Requirements:**

- OpenSSL needs to be installed and on your `PATH`. The Bash scripts need it, and so do the PowerShell chain checking, diagnostics and conversion scripts.
- You need Bash to run the `.sh` scripts and PowerShell to run the `.ps1` scripts.
- The remote scripts need network access to the target servers.

**3. Run The Bash Scripts:**

- Open your terminal and navigate to the project folder.
- Run any of the scripts like this:

```
bash bash/chain_check.sh local ./certificate.crt ./intermediate.crt
bash bash/chain_check.sh remote example.com
bash bash/convert_cert.sh detect ./certificate.crt
bash bash/convert_cert.sh der-to-pem ./certificate.der ./certificate.pem
bash bash/diagnostics.sh ./certificate.crt ./intermediate.crt example.com
bash bash/remote_cert_check.sh example.com
bash bash/auto_remote_cert_check.sh example.com
```

- `chain_check.sh` takes `local <certificate> [intermediate]` or `remote <domain> [port]`.
- `convert_cert.sh` supports `detect`, `der-to-pem`, `pem-to-der`, `pem-to-pfx` and `pfx-to-pem`. Run it without valid arguments to see the usage details.
- The remote Bash scripts save the retrieved chain data in `./certs/`.

**4. Run The PowerShell Scripts:**

- Open PowerShell and navigate to the project folder.
- These scripts are interactive, so run them and follow the prompts:

```
.\powershell\chain_check.ps1
.\powershell\convert_cert.ps1
.\powershell\diagnostics.ps1
.\powershell\remote_cert_check.ps1
.\powershell\remote_cert_check_file.ps1
```

- `remote_cert_check.ps1` asks for one HTTPS URL.
- `remote_cert_check_file.ps1` asks for a text file with one HTTPS URL per line.

**5. Things To Know:**

- When converting PFX to PEM, `convert_cert.ps1` exports an unencrypted private key by default. Enter `--encrypted` at the prompt if you want the private key encrypted in the PEM output.
- Remote chain retrieval shows you the chain, but it does not guarantee the chain is trusted.

## Licenses

License is located in the root of the repository.