<#
.SYNOPSIS
Exports Active Directory user accounts that have no AccountExpirationDate set.
#>
param(
    [string]$OutputPath = "C:\Scripts\AccountsNoExpiration.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$OutputDir = Split-Path -Path $OutputPath -Parent
if ($OutputDir -and -not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

Get-ADUser -Filter { -not (AccountExpirationDate -like "*") } -Properties AccountExpirationDate |
    Select-Object -Property Name, SamAccountName, Enabled, AccountExpirationDate, DistinguishedName |
    Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

Write-Host "Accounts without expiration date exported to $OutputPath" -ForegroundColor Green
