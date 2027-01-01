<#
.SYNOPSIS
Performs bulk forward DNS lookup, reverse DNS lookup, and ping status checks, exporting results to CSV.
#>
param(
    [string]$HostListPath = "C:\Scripts\Bulk-DNS-Lookup\hostlist.txt",
    [string]$DnsResults   = "C:\Scripts\Bulk-DNS-Lookup\IP_address.csv"
)

if (-not (Test-Path -Path $HostListPath)) {
    Write-Error "Host list file not found at $HostListPath"
    exit 1
}

$OutputDir = Split-Path -Path $DnsResults -Parent
if ($OutputDir -and -not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

$comps = Get-Content -Path $HostListPath | Where-Object { $_.Trim() -ne "" }
$counter = 1

$Results = foreach ($comp in $comps) {
    $status = "Processing system {0} of {1}: {2}" -f $counter, $comps.Count, $comp
    Write-Progress -Activity "Resolving DNS" -Status $status -PercentComplete (($counter / $comps.Count) * 100)
    $counter++

    try {
        $TempIP = ([System.Net.Dns]::GetHostAddresses($comp)) | Select-Object -First 1 -ExpandProperty IPAddressToString
        $ReverseName = ([System.Net.Dns]::GetHostEntry($TempIP)).HostName
    }
    catch {
        $TempIP = "Resolution Failed"
        $ReverseName = "N/A"
    }

    $ping = Get-CimInstance -ClassName Win32_PingStatus -Filter "Address='$comp'" -ErrorAction SilentlyContinue
    $pingStatus = switch ($ping.StatusCode) {
        0       { "Host Online" }
        11003   { "Destination Host Unreachable" }
        11010   { "Request Timed Out" }
        $null   { "NoDNS" }
        default { "StatusCode: $($ping.StatusCode)" }
    }

    [PSCustomObject]@{
        ComputerName = $comp
        ResolvesToIP = $TempIP
        IPResolvesTo = $ReverseName
        PingStatus   = $pingStatus
    }
}

$Results | Export-Csv -Path $DnsResults -NoTypeInformation -Encoding UTF8
Write-Host "DNS and ping results saved to $DnsResults" -ForegroundColor Green
