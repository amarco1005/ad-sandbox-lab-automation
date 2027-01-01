<#
.SYNOPSIS
Downloads AD FS Federation Metadata XML to a local directory.
#>
param(
    [string]$OutputDir = "C:\adfs-doc"
)

if (-not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

$mUrl = (Get-ADFSEndpoint | Where-Object { $_.Protocol -eq "Federation Metadata" }).FullUrl.ToString()
$OutputFile = Join-Path -Path $OutputDir -ChildPath "metadata.xml"

Invoke-WebRequest -Uri $mUrl -OutFile $OutputFile -ErrorAction Stop

Write-Host "ADFS Federation Metadata exported to $OutputFile" -ForegroundColor Green
