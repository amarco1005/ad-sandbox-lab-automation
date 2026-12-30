<#
.SYNOPSIS
Creates Active Directory security groups inside a nested Tier 0 OU structure.
#>

Import-Module ActiveDirectory -ErrorAction Stop

$GroupParams = @{
    Name           = "Tier 0 Computers"
    SamAccountName = "Tier 0 Computers"
    GroupCategory  = "Security"
    GroupScope     = "Global"
    DisplayName    = "Tier 0 Computers"
    Path           = "OU=Groups,OU=Tier 0,OU=AdminTier,DC=*****,DC=***"
    Description    = "Members of this group are Tier 0 Administrators"
}

try {
    New-ADGroup @GroupParams -ErrorAction Stop
    Write-Output "Successfully created group: $($GroupParams.Name)"
}
catch {
    Write-Error "Failed to create group '$($GroupParams.Name)': $_"
}
