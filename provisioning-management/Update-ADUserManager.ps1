<#
.SYNOPSIS
Add or update a user's Manager in Active Directory from a CSV file (columns: Name, Manager).
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [Parameter(Position = 0, Mandatory = $true, ValueFromPipeline = $true)]
    [ValidateScript({ Test-Path $_ })]
    [string]$File
)

Begin {
    Import-Module ActiveDirectory -ErrorAction Stop
    $Users  = Import-Csv -Path $File
    $Report = @()
}

Process {
    foreach ($User in $Users) {
        $Sam = $User.Name
        try {
            $ADUser = Get-ADUser -Filter "SamAccountName -eq '$Sam'" -ErrorAction Stop
            if ($ADUser -and $PSCmdlet.ShouldProcess($Sam, "Set Manager to '$($User.Manager)'")) {
                $ADUser | Set-ADUser -Manager $User.Manager -ErrorAction Stop
                $Report += Get-ADUser -Filter "SamAccountName -eq '$Sam'" -Properties Manager |
                    Select-Object Name, @{ N = 'Manager'; E = { (Get-ADUser $_.Manager).Name } }
                Write-Verbose "Record updated for $Sam"
            }
        }
        catch {
            Write-Error "$Sam or manager '$($User.Manager)' could not be updated: $_"
        }
    }
}

End {
    $TempFile = [System.IO.Path]::GetTempFileName()
    $Report | Out-File -FilePath $TempFile
    Write-Verbose "Opening report: $TempFile"
    Notepad $TempFile
}
