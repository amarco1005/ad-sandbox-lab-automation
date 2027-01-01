<#
.SYNOPSIS
Updates Active Directory users in bulk from a CSV file with dry-run support and logging.
.NOTES
Based on UpdateUsersCsv.ps1 by Richard L. Mueller (Version 1.0).
Dry-run enabled by default ($Update = $false).
#>
[CmdletBinding()]
param(
    [string]$CsvFile = ".\Users.csv",
    [string]$LogFile = ".\UpdateUsersCsv.log",
    [string[]]$Fields = @("title", "Enabled", "manager", "AccountExpirationDate", "mobile", "otherMobile"),
    [bool]$Update = $false,
    [int]$MaxErrorsAllowed = 6
)

function Format-RightJustify {
    param([int]$IntValue, [int]$Size)
    $Padded = "          $('{0:n0}' -f $IntValue)"
    return $Padded.Substring($Padded.Length - $Size, $Size)
}

Add-Content -Path $LogFile -Value "================================================" -ErrorAction Stop
Add-Content -Path $LogFile -Value "Update-ADUsersFromCsv.ps1"
Add-Content -Path $LogFile -Value "CSV: $CsvFile | Started: $(Get-Date) | Update: $Update | MaxErrors: $MaxErrorsAllowed"
Add-Content -Path $LogFile -Value "------------------------------------------------"

try {
    Import-Module ActiveDirectory -ErrorAction Stop -WarningAction Stop
}
catch {
    Add-Content -Path $LogFile -Value "## ActiveDirectory module not found: $_"
    Write-Error "ActiveDirectory module not found. See $LogFile"
    return
}

try {
    $Users = Import-Csv -Path $CsvFile -ErrorAction Stop
}
catch {
    Add-Content -Path $LogFile -Value "## Invalid CSV file '$CsvFile': $_"
    Write-Error "Invalid CSV file '$CsvFile'. See $LogFile"
    return
}

$Total = 0; $Updated = 0; $NotChanged = 0; $NotFound = 0; $Errors = 0

foreach ($User in $Users) {
    $ID = $User.UserID.Trim()
    try {
        $ADUser = Get-ADUser -Identity $ID -Properties $Fields -ErrorAction Stop
    }
    catch {
        $NotFound++
        $Errors++
        Add-Content -Path $LogFile -Value "User with ID '$ID' not found or error: $_"
        if ($Errors -gt $MaxErrorsAllowed) {
            Write-Warning "Max errors ($MaxErrorsAllowed) exceeded. Aborting."
            break
        }
        continue
    }

    $Total++
    $AttrReplace = @{}
    $AttrClear   = @()
    $SetParams   = @{}

    foreach ($Field in $Fields) {
        $RawValue = $User.$Field
        if ($null -eq $RawValue) { continue }
        $Value = $RawValue.Trim()
        if ([string]::IsNullOrEmpty($Value)) { continue }

        $ADValue = $ADUser.$Field
        if ($Value -eq "<delete>") {
            if ($null -ne $ADValue) {
                if ($Field -eq "AccountExpirationDate") {
                    $AttrReplace["accountExpires"] = 9223372036854775807
                }
                else {
                    $AttrClear += $Field
                }
            }
            continue
        }

        switch ($Field) {
            "AccountExpirationDate" { $SetParams["AccountExpirationDate"] = [datetime]$Value }
            "Enabled"               { $SetParams["Enabled"] = [System.Convert]::ToBoolean($Value.TrimStart('$')) }
            "Manager"               { $SetParams["Manager"] = $Value }
            "PasswordNeverExpires"  { $SetParams["PasswordNeverExpires"] = [System.Convert]::ToBoolean($Value.TrimStart('$')) }
            "SmartcardLogonRequired"{ $SetParams["SmartcardLogonRequired"] = [System.Convert]::ToBoolean($Value.TrimStart('$')) }
            default {
                if ($Value -ne "$ADValue") {
                    $AttrReplace[$Field] = $Value
                }
            }
        }
    }

    if ($AttrReplace.Count -eq 0 -and $AttrClear.Count -eq 0 -and $SetParams.Count -eq 0) {
        Add-Content -Path $LogFile -Value "No change for user $ID"
        $NotChanged++
        continue
    }

    if (-not $Update) {
        Add-Content -Path $LogFile -Value "[DRY-RUN] User $ID could be updated (Replace: $($AttrReplace.Count), Clear: $($AttrClear.Count), Params: $($SetParams.Keys -join ','))"
        $Updated++
        continue
    }

    try {
        if ($AttrReplace.Count -gt 0) { $SetParams["Replace"] = $AttrReplace }
        if ($AttrClear.Count -gt 0)   { $SetParams["Clear"]   = $AttrClear }
        Set-ADUser -Identity $ID @SetParams -ErrorAction Stop
        Add-Content -Path $LogFile -Value "Updated User: $ID"
        $Updated++
    }
    catch {
        $Errors++
        Add-Content -Path $LogFile -Value "## Error updating user '$ID': $_"
        if ($Errors -gt $MaxErrorsAllowed) {
            Write-Warning "Max errors ($MaxErrorsAllowed) exceeded. Aborting."
            break
        }
    }
}

$TotalSize = "$('{0:n0}' -f ($Total + $NotFound))".Length
Add-Content -Path $LogFile -Value "------------------------------------------------"
Add-Content -Path $LogFile -Value "Finished: $(Get-Date)"
Add-Content -Path $LogFile -Value "Processed: $(Format-RightJustify $Total $TotalSize) | Updated/Candidate: $(Format-RightJustify $Updated $TotalSize) | Unchanged: $(Format-RightJustify $NotChanged $TotalSize) | NotFound: $(Format-RightJustify $NotFound $TotalSize) | Errors: $(Format-RightJustify $Errors $TotalSize)"
Write-Host "Done. See log file: $LogFile" -ForegroundColor Green
