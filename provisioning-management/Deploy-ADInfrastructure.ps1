<#
.SYNOPSIS
Master orchestrator script that runs OU, Group, and User creation scripts in sequence.
#>
Import-Module ActiveDirectory -ErrorAction Stop

$OU_Script    = Join-Path -Path $PSScriptRoot -ChildPath "New-ADOUsFromCsv.ps1"
$Group_Script = Join-Path -Path $PSScriptRoot -ChildPath "New-ADGroupsFromCsv.ps1"
$User_Script  = Join-Path -Path $PSScriptRoot -ChildPath "Import-ADUsersFromCSV.ps1"

Write-Host "Starting Active Directory object creation..." -ForegroundColor Cyan

if (Test-Path -Path $OU_Script) {
    Write-Host "Running OU creation script..."
    & $OU_Script
} else {
    Write-Error "OU script not found at $OU_Script"
}

if (Test-Path -Path $Group_Script) {
    Write-Host "Running Group creation script..."
    & $Group_Script
} else {
    Write-Error "Group script not found at $Group_Script"
}

if (Test-Path -Path $User_Script) {
    Write-Host "Running User creation script..."
    & $User_Script
} else {
    Write-Error "User script not found at $User_Script"
}

Write-Host "Active Directory object creation complete." -ForegroundColor Green
