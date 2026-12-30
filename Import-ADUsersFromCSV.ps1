# Import Active Directory module for running AD cmdlets
# Author: ***
# Website: ***

Import-Module ActiveDirectory

# Store the data from the CSV in the $Users variable
$Users = Import-Csv "***\userslab3-27.csv"

# Loop through each row containing user details in the CSV file
foreach ($User in $Users) {
    # Read user data from each field in each row
    $Username = $User.SamAccountName

    # Check to see if the user already exists in AD
    if (Get-ADUser -Filter { SamAccountName -eq $Username }) {
        # If user does exist, give a warning
        Write-Warning "A user account with username $Username already exists in Active Directory."
    }
    else {
        # User does not exist then proceed to create the new user account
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
        } # end $userProps

        New-ADUser @userProps
        # Write-Host "The user account $Username is created." -ForegroundColor Cyan
    } # end else
}
