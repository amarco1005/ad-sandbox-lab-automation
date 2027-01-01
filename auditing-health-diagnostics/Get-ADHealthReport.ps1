#############################################################################
#       Author: ***
#       Reviewer: ***
#       Date: ***
#       Status: Ping, Netlogon, NTDS, DNS, DCdiag Test (Replication, Netlogons, Services)
#       Description: AD Health Status
#############################################################################

$reportpath = ".\ADReport.htm"
if (-not (Test-Path -Path $reportpath)) {
    New-Item -Path $reportpath -ItemType File -Force | Out-Null
}

$smtphost = "***"
$from     = "***@***"
$to       = "***@***"
$timeout  = 60

$report = $reportpath
Clear-Content -Path $report

Add-Content -Path $report @"
<html>
<head>
<meta http-equiv='Content-Type' content='text/html; charset=iso-8859-1'>
<title>Active Directory Status Report</title>
<style type="text/css">
td {
    font-family: Tahoma;
    font-size: 11px;
    border: 1px solid #999999;
    padding: 2px 4px;
}
body {
    margin: 5px 0px 10px 5px;
}
table {
    border: thin solid #000000;
}
</style>
</head>
<body>
<table width='100%'>
<tr bgcolor='Lavender'>
<td colspan='8' height='25' align='center'>
<font face='tahoma' color='#003399' size='4'><strong>Active Directory Health Check</strong></font>
</td>
</tr>
</table>
<table width='100%'>
<tr bgcolor='IndianRed'>
<td width='15%' align='center'><b>Identity</b></td>
<td width='12%' align='center'><b>PingStatus</b></td>
<td width='12%' align='center'><b>NetlogonService</b></td>
<td width='12%' align='center'><b>NTDSService</b></td>
<td width='12%' align='center'><b>DNSServiceStatus</b></td>
<td width='12%' align='center'><b>NetlogonsTest</b></td>
<td width='12%' align='center'><b>ReplicationTest</b></td>
<td width='13%' align='center'><b>ServicesTest</b></td>
</tr>
"@

$getForest = [System.DirectoryServices.ActiveDirectory.Forest]::GetCurrentForest()
$DCServers = $getForest.Domains | ForEach-Object { $_.DomainControllers } | ForEach-Object { $_.Name }

foreach ($DC in $DCServers) {
    $Identity = $DC
    Add-Content -Path $report "<tr>"

    if (Test-Connection -ComputerName $DC -Count 1 -Quiet -ErrorAction SilentlyContinue) {
        Write-Host "$DC`tPing Success" -ForegroundColor Green
        Add-Content -Path $report "<td bgcolor='GainsBoro' align='center'><b>$Identity</b></td>"
        Add-Content -Path $report "<td bgcolor='Aquamarine' align='center'><b>Success</b></td>"

        foreach ($svcName in @("Netlogon", "NTDS", "DNS")) {
            $job = Start-Job -ScriptBlock {
                param($Computer, $Service)
                Get-Service -ComputerName $Computer -Name $Service -ErrorAction SilentlyContinue
            } -ArgumentList $DC, $svcName

            Wait-Job -Job $job -Timeout $timeout | Out-Null
            if ($job.State -eq "Running") {
                Write-Host "$DC`t$svcName Service TimeOut" -ForegroundColor Yellow
                Add-Content -Path $report "<td bgcolor='Yellow' align='center'><b>${svcName}Timeout</b></td>"
                Stop-Job -Job $job
            }
            else {
                $svcResult = Receive-Job -Job $job
                if ($svcResult.Status -eq "Running") {
                    Write-Host "$DC`t$($svcResult.Name)`t$($svcResult.Status)" -ForegroundColor Green
                    Add-Content -Path $report "<td bgcolor='Aquamarine' align='center'><b>$($svcResult.Status)</b></td>"
                }
                else {
                    $stateText = if ($svcResult.Status) { $svcResult.Status } else { "NotFound" }
                    Write-Host "$DC`t$svcName`t$stateText" -ForegroundColor Red
                    Add-Content -Path $report "<td bgcolor='Red' align='center'><b>$stateText</b></td>"
                }
            }
            Remove-Job -Job $job -Force
        }

        foreach ($testName in @("NetLogons", "Replications", "Services")) {
            $job = Start-Job -ScriptBlock {
                param($Computer, $Test)
                dcdiag /test:$Test /s:$Computer
            } -ArgumentList $DC, $testName

            Wait-Job -Job $job -Timeout $timeout | Out-Null
            if ($job.State -eq "Running") {
                Write-Host "$DC`t$testName Test TimeOut" -ForegroundColor Yellow
                Add-Content -Path $report "<td bgcolor='Yellow' align='center'><b>${testName}Timeout</b></td>"
                Stop-Job -Job $job
            }
            else {
                $diagResult = Receive-Job -Job $job
                if ($diagResult -match "passed test $testName") {
                    Write-Host "$DC`t$testName Test passed" -ForegroundColor Green
                    Add-Content -Path $report "<td bgcolor='Aquamarine' align='center'><b>${testName}Passed</b></td>"
                }
                else {
                    Write-Host "$DC`t$testName Test Failed" -ForegroundColor Red
                    Add-Content -Path $report "<td bgcolor='Red' align='center'><b>${testName}Fail</b></td>"
                }
            }
            Remove-Job -Job $job -Force
        }
    }
    else {
        Write-Host "$DC`tPing Fail" -ForegroundColor Red
        Add-Content -Path $report "<td bgcolor='GainsBoro' align='center'><b>$Identity</b></td>"
        for ($i = 0; $i -lt 7; $i++) {
            Add-Content -Path $report "<td bgcolor='Red' align='center'><b>Ping Fail</b></td>"
        }
    }

    Add-Content -Path $report "</tr>"
}

Add-Content -Path $report "</table></body></html>"

$subject = "Active Directory Health Monitor"
$body    = Get-Content -Path $report -Raw
$smtp    = New-Object System.Net.Mail.SmtpClient $smtphost
$msg     = New-Object System.Net.Mail.MailMessage $from, $to, $subject, $body
$msg.IsBodyHtml = $true
$smtp.Send($msg)
