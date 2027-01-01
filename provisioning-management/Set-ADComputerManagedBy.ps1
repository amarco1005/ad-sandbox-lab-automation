<#
.SYNOPSIS
Bulk updates the ManagedBy attribute on AD computer accounts from a CSV file.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = ".\Computer_ManagedBy_list.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$Rows = Import-Csv -Path $CsvPath
foreach ($Row in $Rows) {
    $Computer = $Row.ComputerName
    $User     = $Row.UserName

    try {
        if ($PSCmdlet.ShouldProcess($Computer, "Set ManagedBy to '$User'")) {
            Set-ADComputer -Identity $Computer -ManagedBy $User -ErrorAction Stop
            Write-Host "Updated '$Computer' -> ManagedBy: $User" -ForegroundColor Green
        }
    }
    catch {
        Write-Error "Failed to update '$Computer': $_"
    }
}
