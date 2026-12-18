# SSL Certificate Toolkit

Small Bash and PowerShell utilities for inspecting certificates, checking certificate chains, converting certificate formats, and retrieving remote certificate information.

## Requirements

- OpenSSL must be installed and available on `PATH` for the Bash scripts and the PowerShell chain-checking, diagnostics, and conversion scripts.
- Bash is required to run the `.sh` scripts.
- PowerShell is required to run the `.ps1` scripts.
- Remote certificate scripts need network access to the target servers.

## Bash scripts

| Script | Purpose |
| --- | --- |
| `bash/chain_check.sh` | Verify a local certificate chain or display a remote server's certificate chain. |
| `bash/convert_cert.sh` | Detect PEM/DER files and convert between DER, PEM, and PKCS#12 formats. |
| `bash/diagnostics.sh` | Display certificate dates and SANs, and optionally check a hostname and chain. |
| `bash/remote_cert_check.sh` | Retrieve a remote certificate and print its serial, expiry, SANs, issuer, and SHA-256 fingerprint. |
| `bash/auto_remote_cert_check.sh` | Retrieve a remote certificate and report whether it is expired or expires today. |

### Examples

```bash
bash bash/chain_check.sh local ./certificate.crt ./intermediate.crt
bash bash/chain_check.sh remote example.com
bash bash/convert_cert.sh detect ./certificate.crt
bash bash/convert_cert.sh der-to-pem ./certificate.der ./certificate.pem
bash bash/diagnostics.sh ./certificate.crt ./intermediate.crt example.com
bash bash/remote_cert_check.sh example.com
bash bash/auto_remote_cert_check.sh example.com
```

`chain_check.sh` accepts `local <certificate> [intermediate]` or `remote <domain> [port]`; the remote port defaults to 443.

`convert_cert.sh` supports `detect`, `der-to-pem`, `pem-to-der`, `pem-to-pfx`, and `pfx-to-pem`. Run it without valid arguments to see the usage details.

The remote Bash scripts save retrieved chain data under `./certs/`.

## PowerShell scripts

| Script | Purpose |
| --- | --- |
| `powershell/chain_check.ps1` | Interactively verify a local chain or display a remote server's chain. |
| `powershell/convert_cert.ps1` | Interactive menu for detecting and converting certificate formats. |
| `powershell/diagnostics.ps1` | Display certificate dates and SANs, and optionally check a hostname and chain. |
| `powershell/remote_cert_check.ps1` | Prompt for one HTTPS URL and display its certificate details. |
| `powershell/remote_cert_check_file.ps1` | Read HTTPS URLs from a file and display certificate details for each. |

Run the interactive scripts with:

```powershell
.\powershell\chain_check.ps1
.\powershell\convert_cert.ps1
.\powershell\diagnostics.ps1
.\powershell\remote_cert_check.ps1
.\powershell\remote_cert_check_file.ps1
```

The PowerShell remote-check scripts use .NET TLS APIs. The file-based script prompts for a text file containing one HTTPS URL per line.

## Notes

- The diagnostics scripts return a nonzero exit status when hostname or chain verification fails.
- When converting PFX to PEM, `powershell/convert_cert.ps1` exports an unencrypted private key by default. Enter `--encrypted` at the prompt to encrypt the private key in the PEM output.
- Remote chain retrieval displays the chain but does not itself guarantee that the chain is trusted.
