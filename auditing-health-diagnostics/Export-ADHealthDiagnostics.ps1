<#
.SYNOPSIS
Runs repadmin, dcdiag, and net share diagnostics and saves text reports.
#>
param(
    [string]$OutputDir = "C:\AD_HealthCheck"
)

if (-not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

repadmin /showrepl > (Join-Path $OutputDir "REPAdmin.txt")
dcdiag /c > (Join-Path $OutputDir "DNS.txt")
net share > (Join-Path $OutputDir "Netshare.txt")
dcdiag /test:knowsofroleholders /v > (Join-Path $OutputDir "dcfroholder.txt")
dcdiag /test:fsmocheck > (Join-Path $OutputDir "fsmo.txt")

Write-Host "AD health diagnostics exported to $OutputDir" -ForegroundColor Green
