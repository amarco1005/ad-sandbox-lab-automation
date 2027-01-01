<#
.SYNOPSIS
Adds Active Directory users to groups from a CSV file (columns: username, groupname).
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = "C:\Scripts\CSV\add_usergroups.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$users = Import-Csv -Path $CsvPath

foreach ($user in $users) {
    try {
        if ($PSCmdlet.ShouldProcess($user.username, "Add to group '$($user.groupname)'")) {
            Add-ADGroupMember -Identity $user.groupname -Members $user.username -ErrorAction Stop
            Write-Host "$($user.username) successfully added to $($user.groupname)" -ForegroundColor Green
        }
    }
    catch {
        Write-Error "Failed to add '$($user.username)' to '$($user.groupname)': $_"
    }
}
