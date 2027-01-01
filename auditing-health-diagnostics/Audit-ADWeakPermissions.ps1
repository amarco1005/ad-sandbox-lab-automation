#Requires -Module ActiveDirectory

<#
.SYNOPSIS
    Identifies dangerous permissions in Active Directory with attack path detection.

.DESCRIPTION
    This script searches for dangerous permissions (GenericAll, WriteDACL, ResetPassword, etc.)
    on high-value targets, particularly administrative accounts and groups. It performs attack
    path analysis to identify privilege escalation opportunities.

.PARAMETER SearchBase
    Distinguished Name of the search starting point. Default: entire domain.

.PARAMETER OutputPath
    Path to save output file. Default: current directory.

.EXAMPLE
    .\Audit-ADWeakPermissions.ps1 -OutputPath "C:\Audits"
    .\Audit-ADWeakPermissions.ps1 -SearchBase "OU=AdminObjects,DC=contoso,DC=com" -OutputPath "C:\Audits"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false, HelpMessage = "Search base distinguished name")]
    [ValidateNotNullOrEmpty()]
    [string]$SearchBase,

    [Parameter(Mandatory = $false, HelpMessage = "Output file path")]
    [ValidateNotNullOrEmpty()]
    [string]$OutputPath = (Get-Location).Path
)

function Write-LogEntry {
    param([string]$Message, [ValidateSet('Info', 'Warning', 'Error')][string]$Level = 'Info')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-Host "[$timestamp] [$Level] $Message"
}

function Test-ADConnection {
    try {
        $null = Get-ADDomain -ErrorAction Stop
        Write-LogEntry "Connected to Active Directory successfully." Info
        return $true
    }
    catch {
        Write-LogEntry "Failed to connect to Active Directory: $_" Error
        return $false
    }
}

function Get-HighValueTargets {
    try {
        Write-LogEntry "Identifying high-value targets..." Info

        $adminGroups = @()
        $adminGroupNames = @('Domain Admins', 'Enterprise Admins', 'Schema Admins', 'Administrators')

        foreach ($groupName in $adminGroupNames) {
            $group = Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue
            if ($group) { $adminGroups += $group.DistinguishedName }
        }

        $params = @{
            Filter      = "*"
            Properties  = 'nTSecurityDescriptor'
            ErrorAction = 'Stop'
        }

        if (-not [string]::IsNullOrEmpty($SearchBase)) {
            $params['SearchBase'] = $SearchBase
        }

        $objects = Get-ADObject @params

        $hvTargets = @()
        foreach ($obj in $objects) {
            if ($obj.ObjectClass -in @('group', 'user') -or
                $obj.DistinguishedName -in $adminGroups -or
                $obj.Name -match '(admin|domain|forest|schema)') {
                $hvTargets += $obj
            }
        }

        Write-LogEntry "Found $($hvTargets.Count) high-value target(s)." Info
        return $hvTargets
    }
    catch {
        Write-LogEntry "Error identifying high-value targets: $_" Error
        return @()
    }
}

function Find-DangerousPermissions {
    param([object]$TargetObject)

    $dangerousRights = @('GenericAll', 'WriteDACL', 'ResetPassword', 'WriteProperty', 'CreateChild', 'DeleteChild')
    $findings = @()

    try {
        $secDescriptor = $TargetObject.nTSecurityDescriptor
        if ($null -eq $secDescriptor) { return $null }

        $acl = $secDescriptor.GetAccessRules($false, $true, [System.Security.Principal.SecurityIdentifier])

        foreach ($ace in $acl) {
            if ($ace.AccessControlType -eq 'Allow') {
                $rights = $ace.ActiveDirectoryRights.ToString()

                foreach ($dangerousRight in $dangerousRights) {
                    if ($rights -match $dangerousRight) {
                        $principal = try {
                            $sid = [System.Security.Principal.SecurityIdentifier]$ace.IdentityReference
                            $sid.Translate([System.Security.Principal.NTAccount]).Value
                        }
                        catch { $ace.IdentityReference.Value }

                        $finding = [PSCustomObject]@{
                            TargetObject      = $TargetObject.Name
                            TargetObjectClass = $TargetObject.ObjectClass
                            TargetDN          = $TargetObject.DistinguishedName
                            Principal         = $principal
                            DangerousRight    = $dangerousRight
                            FullRights        = $rights
                            InheritanceType   = $ace.InheritanceType
                            IsInherited       = $ace.IsInherited
                            AttackVector      = Get-AttackVector -Right $dangerousRight -TargetClass $TargetObject.ObjectClass
                            SeverityLevel     = Get-SeverityLevel -Right $dangerousRight
                        }

                        $findings += $finding
                    }
                }
            }
        }
    }
    catch {
        Write-LogEntry "Error analyzing permissions for $($TargetObject.Name): $_" Warning
    }

    if ($findings.Count -gt 0) { return $findings } else { return $null }
}

function Get-AttackVector {
    param(
        [string]$Right,
        [string]$TargetClass
    )

    $vectors = @{
        'GenericAll'    = "Complete control - can modify, delete, take ownership"
        'WriteDACL'     = "Can modify permissions - potential privilege escalation"
        'ResetPassword' = "Can reset password - account takeover"
        'WriteProperty' = "Can modify object properties - depends on target"
        'CreateChild'   = "Can create child objects - depends on parent OU"
        'DeleteChild'   = "Can delete child objects - depends on target"
    }

    return "$($vectors[$Right]) on $TargetClass"
}

function Get-SeverityLevel {
    param([string]$Right)

    $severities = @{
        'GenericAll'    = 'Critical'
        'WriteDACL'     = 'Critical'
        'ResetPassword' = 'High'
        'WriteProperty' = 'High'
        'CreateChild'   = 'Medium'
        'DeleteChild'   = 'Medium'
    }

    return $severities[$Right]
}

try {
    Write-LogEntry "Starting weak permissions audit..." Info

    if (-not (Test-ADConnection)) { exit 1 }

    $hvTargets = Get-HighValueTargets
    if ($hvTargets.Count -eq 0) { exit 0 }

    $allFindings = @()

    foreach ($target in $hvTargets) {
        $findings = Find-DangerousPermissions -TargetObject $target
        if ($null -ne $findings) {
            $allFindings += $findings
        }
    }

    if ($allFindings.Count -eq 0) {
        Write-LogEntry "No dangerous permissions found on high-value targets." Info
        exit 0
    }

    $severityOrder = @{ 'Critical' = 0; 'High' = 1; 'Medium' = 2; 'Low' = 3 }
    $allFindings = $allFindings | Sort-Object { $severityOrder[$_.SeverityLevel] }

    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $fileName = "WeakPermissions_$timestamp.csv"
    $filePath = Join-Path -Path $OutputPath -ChildPath $fileName

    $allFindings | Export-Csv -Path $filePath -NoTypeInformation -Encoding UTF8

    $criticalCount = ($allFindings | Where-Object { $_.SeverityLevel -eq 'Critical' }).Count
    $highCount = ($allFindings | Where-Object { $_.SeverityLevel -eq 'High' }).Count

    Write-LogEntry "Weak permissions audit complete:" Info
    Write-LogEntry "  Total findings: $($allFindings.Count)" Info
    Write-LogEntry "  Critical: $criticalCount, High: $highCount" Warning
    Write-LogEntry "Results exported to $filePath" Info
}
catch {
    Write-LogEntry "Fatal error during weak permissions audit: $_" Error
    exit 1
}
