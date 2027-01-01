<#
.SYNOPSIS
Performs bulk reverse DNS (PTR) lookups from a text file of IP addresses.
#>
param(
    [string]$IpListPath = "C:\Scripts\Bulk-DNS-Lookup\iplist.txt",
    [string]$OutputPath
)

if (-not (Test-Path -Path $IpListPath)) {
    Write-Error "IP list file not found at $IpListPath"
    exit 1
}

$Results = foreach ($ip in (Get-Content -Path $IpListPath)) {
    $ip = $ip.Trim()
    if (-not $ip) { continue }

    try {
        $resolved = ([System.Net.Dns]::GetHostEntry($ip)).HostName
    }
    catch {
        $resolved = "NOT FOUND"
    }

    [PSCustomObject]@{
        IPAddress = $ip
        HostName  = $resolved
    }
}

if ($OutputPath) {
    $OutputDir = Split-Path -Path $OutputPath -Parent
    if ($OutputDir -and -not (Test-Path -Path $OutputDir)) {
        New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
    }
    $Results | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
    Write-Host "Reverse DNS results saved to $OutputPath" -ForegroundColor Green
}
else {
    $Results | Format-Table -AutoSize
}
