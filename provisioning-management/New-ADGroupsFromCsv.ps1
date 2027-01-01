<#
.SYNOPSIS
Bulk creates Active Directory groups from a CSV file (supports optional ManagedBy column).
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = "C:\Scripts\CSV\groupsNew.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$groups = Import-Csv -Path $CsvPath

foreach ($group in $groups) {
    $groupProps = @{
        Name          = $group.name
        Path          = $group.path
        GroupScope    = $group.scope
        GroupCategory = $group.category
        Description   = $group.description
    }

    if (-not [string]::IsNullOrWhiteSpace($group.ManagedBy)) {
        $groupProps.ManagedBy = $group.ManagedBy
    }

    try {
        if ($PSCmdlet.ShouldProcess($group.name, "Create AD Group")) {
            New-ADGroup @groupProps -ErrorAction Stop
            Write-Host "Created group: $($group.name)" -ForegroundColor Green
        }
    }
    catch {
        Write-Error "Failed to create group '$($group.name)': $_"
    }
}
