<#
.SYNOPSIS
Exports Active Directory accounts with PasswordNeverExpires enabled to CSV.
#>
param(
    [string]$OutputPath = "C:\Scripts\PasswordNeverExpires.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$OutputDir = Split-Path -Path $OutputPath -Parent
if ($OutputDir -and -not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

Search-ADAccount -PasswordNeverExpires |
    Select-Object -Property Name, DistinguishedName |
    Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8

Write-Host "Accounts with PasswordNeverExpires exported to $OutputPath" -ForegroundColor Green
