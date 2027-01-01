<#
.SYNOPSIS
Creates an Active Directory security group inside a nested Tier 0 OU structure.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param()

Import-Module ActiveDirectory -ErrorAction Stop

$GroupParams = @{
    Name           = "Tier 0 Computers"
    SamAccountName = "Tier0_Computers"
    GroupCategory  = "Security"
    GroupScope     = "Global"
    DisplayName    = "Tier 0 Computers"
    Path           = "OU=Groups,OU=Tier 0,OU=AdminTier,DC=*****,DC=***"
    Description    = "Members of this group are Tier 0 Administrators"
}

try {
    if ($PSCmdlet.ShouldProcess($GroupParams.Name, "Create AD Security Group")) {
        New-ADGroup @GroupParams -ErrorAction Stop
        Write-Output "Successfully created group: $($GroupParams.Name)"
    }
}
catch {
    Write-Error "Failed to create group '$($GroupParams.Name)': $_"
}
