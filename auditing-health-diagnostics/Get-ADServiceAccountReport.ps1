<#
.SYNOPSIS
Reads service configurations from enabled Windows Servers in the current domain
and generates an HTML report of domain accounts used as service logon accounts.
.NOTES
Original concept credited to community script; modernized to use Get-CimInstance.
Personal contact details scrubbed for public portfolio use.
#>
[CmdletBinding()]
param(
    [string]$ReportFile = "C:\temp\report-serviceaccounts.html",
    [int]$MaxThreads    = 10
)

$ErrorActionPreference = "Stop"
$CurrentDomain   = $env:USERDOMAIN.ToUpper()
$ServiceAccounts = @{}
[string[]]$Warnings = @()

$ReadServiceAccounts = {
    param($Hostname)
    if (Test-Connection -ComputerName $Hostname -Count 2 -Quiet) {
        try {
            Get-CimInstance -ClassName Win32_Service -ComputerName $Hostname -Property Name, StartName, SystemName -ErrorAction Stop
        }
        catch {
            "Failed to retrieve data from $Hostname : $($_.Exception.Message)"
        }
    }
    else {
        "$Hostname is unreachable"
    }
}

function Process-CompletedJobs {
    $Jobs = Get-Job -State Completed
    foreach ($Job in $Jobs) {
        $Data = Receive-Job -Job $Job
        Remove-Job -Job $Job -Force

        if ($Data -is [array]) {
            $ServiceList = $Data | Where-Object { $_.StartName -and $_.StartName.ToUpper().StartsWith($CurrentDomain) }
            foreach ($Service in $ServiceList) {
                $Account    = $Service.StartName
                $Occurrence = "`"$($Service.Name)`" service on $($Service.SystemName)"
                if ($script:ServiceAccounts.Contains($Account)) {
                    $script:ServiceAccounts[$Account] += $Occurrence
                }
                else {
                    $script:ServiceAccounts[$Account] = @($Occurrence)
                }
            }
        }
        elseif ($Data -is [string]) {
            $script:Warnings += $Data
            Write-Warning $Data
        }
    }
}

Import-Module ActiveDirectory -ErrorAction Stop

Write-Progress -Activity "Retrieving server list from Active Directory" -Status "Processing..." -PercentComplete 0
$ServerList = Get-ADComputer -Filter "OperatingSystem -like 'Windows Server*' -and Enabled -eq 'True'" -Properties DNSHostName, cn

$CountServers = 0
foreach ($Server in $ServerList) {
    Start-Job -ScriptBlock $ReadServiceAccounts -Name "read_$($Server.cn)" -ArgumentList $Server.DNSHostName | Out-Null
    $CountServers++
    $Percent = if ($ServerList.Count -gt 0) { ($CountServers * 100) / $ServerList.Count } else { 100 }
    Write-Progress -Activity "Retrieving data from servers" -Status "Processing $($Server.cn)..." -PercentComplete $Percent
    while ((Get-Job -State Running).Count -ge $MaxThreads) { Start-Sleep -Seconds 2 }
    Process-CompletedJobs
}

Write-Progress -Activity "Retrieving data from servers" -Status "Waiting for background jobs to complete..." -PercentComplete 100
Get-Job -State Running | Wait-Job -Timeout 30 | Out-Null
Get-Job -State Running | Stop-Job
Process-CompletedJobs

Write-Progress -Activity "Generating report" -Status "Please wait..." -PercentComplete 50
$AccountTable = foreach ($ServiceAccount in $ServiceAccounts.Keys) {
    foreach ($Occurrence in $ServiceAccounts[$ServiceAccount]) {
        [PSCustomObject]@{
            Account = $ServiceAccount
            Usage   = $Occurrence
        }
    }
}

$ReportDir = Split-Path -Path $ReportFile -Parent
if ($ReportDir -and -not (Test-Path -Path $ReportDir)) {
    New-Item -Path $ReportDir -ItemType Directory -Force | Out-Null
}

$WarningHtml = ($Warnings | ForEach-Object { "<p>$_</p>" }) -join "`n"
$TableHtml   = $AccountTable | Sort-Object Account | ConvertTo-Html -Property Account, Usage -Fragment

$Report = @"
<!DOCTYPE html>
<html>
<head>
<style>
TABLE { border-width: 1px; border-style: solid; border-color: black; border-collapse: collapse; white-space: nowrap; }
TH { border-width: 1px; padding: 4px; border-style: solid; border-color: black; }
TD { border-width: 1px; padding: 2px 10px; border-style: solid; border-color: black; }
</style>
</head>
<body>
<h1>Service Account Report for $CurrentDomain Domain</h1>
<p>$($ServerList.Count) servers processed. Discovered $($ServiceAccounts.Count) service accounts.</p>
<h2>Discovered Service Accounts</h2>
$TableHtml
<h2>Warning Messages</h2>
$WarningHtml
</body>
</html>
"@

Write-Progress -Activity "Generating report" -Status "Done" -Completed
$Report | Set-Content -Path $ReportFile -Force
Write-Host "Report saved to: $ReportFile" -ForegroundColor Green
