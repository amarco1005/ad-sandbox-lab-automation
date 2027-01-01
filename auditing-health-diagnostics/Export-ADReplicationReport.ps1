<#
.SYNOPSIS
Exports forest-wide Active Directory replication status via repadmin to CSV.
#>
param(
    [string]$OutputDir = "C:\ADReplicationReport\CSV"
)

if (-not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

$OutputFile = Join-Path -Path $OutputDir -ChildPath "showrepl.csv"
repadmin /showrepl * /csv > $OutputFile

Write-Host "AD replication report saved to $OutputFile" -ForegroundColor Green
