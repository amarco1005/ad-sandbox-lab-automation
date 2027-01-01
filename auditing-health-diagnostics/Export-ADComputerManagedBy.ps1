<#
.SYNOPSIS
Exports AD computer accounts matching a name prefix and their ManagedBy attribute to CSV.
#>
param(
    [string]$NameFilter = "ASCAP*",
    [string]$OutputPath = ".\ManagedBy-List.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

Get-ADComputer -Filter "Name -like '$NameFilter'" -Properties ManagedBy, SamAccountName, Department |
    Select-Object Name, ManagedBy, SamAccountName, Department |
    Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
