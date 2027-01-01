<#
.SYNOPSIS
Synchronizes AD user accounts and group memberships from a CSV file.
.NOTES
CAUTION: If a user's 'groups' column is empty, this script can remove the user account.
Includes -WhatIf support via SupportsShouldProcess for safe dry-runs.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [string]$CsvPath = ".\sync_users.csv",
    [string]$DomainSuffix = "example.com"
)

Import-Module ActiveDirectory -ErrorAction Stop

$ADUsers = Import-Csv -Path $CsvPath

foreach ($User in $ADUsers) {
    $Username  = $User.sAMAccountName
    $Password  = $User.password
    $Firstname = $User.givenName
    $Lastname  = $User.sn
    $Pager     = $User.pager
    $Groups    = if ($User.groups) { $User.groups -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } } else { @() }

    if ($Groups.Count -eq 0) {
        if ($PSCmdlet.ShouldProcess($Username, "Remove AD user (empty groups column in CSV)")) {
            Remove-ADUser -Identity $Username -Confirm:$false
            Write-Output "$Username has no groups; removed from AD."
        }
        continue
    }

    $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$Username'" -Properties MemberOf
    if ($ExistingUser) {
        if ($PSCmdlet.ShouldProcess($Username, "Update existing AD user and reset group memberships")) {
            foreach ($MemberGroup in $ExistingUser.MemberOf) {
                Remove-ADGroupMember -Identity $MemberGroup -Members $ExistingUser.DistinguishedName -Confirm:$false
            }
            Set-ADUser -Identity $Username -Replace @{ Pager = $Pager } -PasswordNeverExpires $true -Enabled $true -EmailAddress "$Username@$DomainSuffix" -DisplayName "$Firstname $Lastname"
            foreach ($Group in $Groups) {
                Add-ADGroupMember -Identity $Group -Members $Username
            }
            Set-ADAccountPassword -Identity $Username -NewPassword (ConvertTo-SecureString $Password -AsPlainText -Force) -Reset
            Write-Output "$Username already existed and has been updated."
        }
    }
    else {
        if ($PSCmdlet.ShouldProcess($Username, "Create new AD user and assign groups")) {
            New-ADUser `
                -SamAccountName $Username `
                -UserPrincipalName "$Username@$DomainSuffix" `
                -Name "$Firstname $Lastname" `
                -GivenName $Firstname `
                -Surname $Lastname `
                -Enabled $true `
                -DisplayName "$Firstname $Lastname" `
                -EmailAddress "$Username@$DomainSuffix" `
                -AccountPassword (ConvertTo-SecureString $Password -AsPlainText -Force) `
                -PasswordNeverExpires $true

            foreach ($Group in $Groups) {
                Add-ADGroupMember -Identity $Group -Members $Username
            }
            Write-Output "$Username was new and has been created."
        }
    }
}
