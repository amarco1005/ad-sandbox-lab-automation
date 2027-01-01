<#
.SYNOPSIS
Bulk creates Active Directory Organizational Units from a CSV file after verifying the parent OU exists.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$CsvPath = "C:\temp\OUs.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

Import-Csv -Path $CsvPath | ForEach-Object {
    if (-not (Get-ADOrganizationalUnit -Identity $_.Path -ErrorAction SilentlyContinue)) {
        Write-Host "Parent OU not found: $($_.Path). Please create it first." -ForegroundColor Yellow
    }
    else {
        try {
            if ($PSCmdlet.ShouldProcess($_.Name, "Create OU in '$($_.Path)'")) {
                New-ADOrganizationalUnit -Name $_.Name -Path $_.Path -ErrorAction Stop
                Write-Host "Created OU: $($_.Name) in $($_.Path)" -ForegroundColor Green
            }
        }
        catch {
            Write-Error "Failed to create OU '$($_.Name)': $_"
        }
    }
}
