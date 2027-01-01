# Import Active Directory module for running AD cmdlets
# Author: ***
# Website: ***

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = "***\userslab3-27.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$Users = Import-Csv -Path $CsvPath

foreach ($User in $Users) {
    $Username = $User.SamAccountName

    if (Get-ADUser -Filter "SamAccountName -eq '$Username'") {
        Write-Warning "A user account with username '$Username' already exists in Active Directory."
        continue
    }

    $userProps = @{
        SamAccountName        = $User.SamAccountName
        Path                  = $User.Path
        GivenName             = $User.GivenName
        Surname               = $User.Surname
        Initials              = $User.Initials
        Name                  = $User.Name
        DisplayName           = $User.DisplayName
        UserPrincipalName     = $User.UserPrincipalName
        Department            = $User.Department
        Description           = $User.Description
        Office                = $User.Office
        OfficePhone           = $User.OfficePhone
        StreetAddress         = $User.StreetAddress
        POBox                 = $User.POBox
        City                  = $User.City
        State                 = $User.State
        PostalCode            = $User.PostalCode
        Title                 = $User.Title
        Company               = $User.Company
        Country               = $User.Country
        EmailAddress          = $User.Email
        AccountPassword       = (ConvertTo-SecureString $User.Password -AsPlainText -Force)
        Enabled               = $true
        ChangePasswordAtLogon = $true
    }

    try {
        if ($PSCmdlet.ShouldProcess($Username, "Create AD User")) {
            New-ADUser @userProps -ErrorAction Stop
            Write-Host "The user account '$Username' was created." -ForegroundColor Cyan
        }
    }
    catch {
        Write-Error "Failed to create user '$Username': $_"
    }
}
