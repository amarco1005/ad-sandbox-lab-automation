<#
.SYNOPSIS
Exports disabled Active Directory user accounts to CSV.
#>
param(
    [string]$OutputPath = "C:\Scripts\DisabledAccounts.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$OutputDir = Split-Path -Path $OutputPath -Parent
if ($OutputDir -and -not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

Search-ADAccount -AccountDisabled -UsersOnly -ResultPageSize 2000 -ResultSetSize $null |
    Select-Object SamAccountName, DistinguishedName |
    Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

Write-Host "Disabled AD accounts exported to $OutputPath" -ForegroundColor Green
