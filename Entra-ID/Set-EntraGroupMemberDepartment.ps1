<#
.SYNOPSIS
Updates the Department attribute for all user members of a Microsoft Entra ID (Azure AD) group.
.EXAMPLE
.\Set-EntraGroupMemberDepartment.ps1 -GroupId "<Entra-Group-Object-ID>" -Department "IT Operations" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$GroupId,

    [Parameter(Mandatory = $true)]
    [string]$Department
)

Import-Module Microsoft.Graph.Groups, Microsoft.Graph.Users -ErrorAction Stop

Connect-MgGraph -Scopes "GroupMember.Read.All", "User.ReadWrite.All" -NoWelcome

try {
    $Members = Get-MgGroupMember -GroupId $GroupId -All

    foreach ($Member in $Members) {
        # Skip nested groups, devices, or service principals
        if ($Member.AdditionalProperties.'@odata.type' -ne '#microsoft.graph.user') {
            continue
        }

        $DisplayName = $Member.AdditionalProperties.displayName
        try {
            if ($PSCmdlet.ShouldProcess($DisplayName, "Set Department to '$Department'")) {
                Update-MgUser -UserId $Member.Id -Department $Department -ErrorAction Stop
                Write-Host "Updated '$DisplayName' -> Department: $Department" -ForegroundColor Green
            }
        }
        catch {
            Write-Error "Failed to update '$DisplayName' ($($Member.Id)): $_"
        }
    }
}
finally {
    Disconnect-MgGraph | Out-Null
}
