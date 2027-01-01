<#
.SYNOPSIS
Finds all AD users in specified OUs and adds them to target security groups.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string[]]$OUs = @(
        "OU=Sales,DC=yourdomain,DC=com",
        "OU=Marketing,DC=yourdomain,DC=com"
    ),
    [string[]]$TargetGroups = @("Global_Sales_Group", "All_Staff_Group")
)

Import-Module ActiveDirectory -ErrorAction Stop

foreach ($OUPath in $OUs) {
    $Users = Get-ADUser -Filter * -SearchBase $OUPath -ErrorAction Stop
    if (-not $Users) { continue }

    foreach ($Group in $TargetGroups) {
        try {
            if ($PSCmdlet.ShouldProcess($Group, "Add $($Users.Count) user(s) from '$OUPath'")) {
                Add-ADGroupMember -Identity $Group -Members $Users -ErrorAction Stop
                Write-Host "Added users from '$OUPath' to '$Group'" -ForegroundColor Green
            }
        }
        catch {
            Write-Error "Failed adding users from '$OUPath' to '$Group': $_"
        }
    }
}
