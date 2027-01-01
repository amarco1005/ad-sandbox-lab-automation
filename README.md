# Active Directory Sandbox Lab Automation

A collection of 26 PowerShell scripts created for my **Active Directory sandbox lab environment**, where I built and managed 3,500 user accounts, nested Organizational Units (OUs), security groups, hybrid Entra ID synchronization, and AD FS infrastructure. All environment-specific values, email addresses, domains, and personal identifiers have been scrubbed and replaced with `***`.

## Prerequisites

* Windows Server or RSAT with the `ActiveDirectory` PowerShell module installed
* `Microsoft.Graph` PowerShell SDK (for Entra ID automation scripts)
* Domain Administrator or delegated OU/Group creation permissions (for provisioning scripts)
* `dcdiag` utility available in `PATH` (for health and replication diagnostics)

## Scripts Overview

### Auditing, Health & Diagnostics (`auditing-health-diagnostics/`)

| Script | Description |
| :--- | :--- |
| `Audit-ADWeakPermissions.ps1` | Audits Active Directory ACLs and permissions to identify overly permissive or weak access rights. |
| `Export-ADComputerManager.ps1` | Exports Active Directory computer objects along with their assigned `ManagedBy` owners. |
| `Export-ADDisabledUsers.ps1` | Queries and exports disabled Active Directory user accounts for lifecycle review and cleanup. |
| `Export-ADFSMetadata.ps1` | Exports Active Directory Federation Services (AD FS) federation metadata for auditing and backup. |
| `Export-ADHealthDiagnostics.ps1` | Collects and exports core Active Directory health and service diagnostic metrics. |
| `Export-ADPasswordNeverExpires.ps1` | Identifies and exports user accounts configured with `PasswordNeverExpires` for security compliance. |
| `Export-ADReplicationReport.ps1` | Generates a detailed Active Directory replication status report across Domain Controllers. |
| `Export-ADUsersNoExpiration.ps1` | Exports active user accounts that lack an account expiration date. |
| `Get-ADHealthReport.ps1` | Runs Ping, Netlogon/NTDS/DNS service checks, and `dcdiag` tests across all Domain Controllers, outputs `ADReport.htm`, and emails the report via SMTP. |
| `Get-ADServiceAccountReport.ps1` | Inventories and reports on Active Directory service accounts, including Managed Service Accounts (MSA/gMSA). |
| `Test-ADFSMORoleHolders.ps1` | Verifies the availability and responsiveness of all five Active Directory FSMO role holders. |

### Provisioning & Management (`provisioning-management/`)

| Script | Description |
| :--- | :--- |
| `Add-ADGroupMembersFromCsv.ps1` | Bulk-adds Active Directory users or objects to target security groups from a CSV input file. |
| `Add-ADUsersFromOUToGroups.ps1` | Automatically adds all user accounts within a specified Organizational Unit to designated AD groups. |
| `Deploy-ADInfrastructure.ps1` | Automates the creation of baseline Organizational Units (OUs) and core directory structure for lab deployment. |
| `Import-ADUsersFromCSV.ps1` | Bulk-imports AD user accounts from a CSV file using parameter splatting, checking for existing `SamAccountName` entries before creation. |
| `New-ADGroupsFromCsv.ps1` | Bulk-creates Active Directory security or distribution groups from a structured CSV file. |
| `New-ADOUFromCsv.ps1` | Bulk-provisions nested Organizational Units (OUs) from a CSV definition file. |
| `New-ADTier0Group.ps1` | Creates a Global Security Group (`Tier 0 Computers`) inside a nested Tier 0 OU hierarchy with structured error handling. |
| `Set-ADComputerManagedBy.ps1` | Bulk-updates the `ManagedBy` attribute on Active Directory computer objects. |
| `Sync-ADUsersAndGroups.ps1` | Synchronizes user attributes and group memberships to maintain consistent RBAC alignment. |
| `Update-ADUserManager.ps1` | Updates the `Manager` attribute across Active Directory user accounts. |
| `Update-ADUsersFromCsv.ps1` | Bulk-modifies existing Active Directory user properties using data from a CSV file. |

### DNS & Networking (`dns-networking/`)

| Script | Description |
| :--- | :--- |
| `Resolve-BulkReverseDns.ps1` | Performs bulk reverse DNS (`PTR`) lookups across a list of IP addresses to validate DNS records. |
| `Test-BulkDnsAndPing.ps1` | Runs bulk forward DNS resolution and ICMP ping connectivity checks across target hosts. |

### Entra ID (`Entra-ID/`)

| Script | Description |
| :--- | :--- |
| `Set-EntraGroupMemberDepartment.ps1` | Updates user department attributes in Microsoft Entra ID based on group membership via Microsoft Graph. |

### Local Tools (`local-tools/`)

| Script | Description |
| :--- | :--- |
| `Initialize-TrainingWorkspace.ps1` | Configures local directories, modules, and environment settings for an administrative lab workstation. |

## Before Running

Replace all `***` placeholders with your lab environment values:

1. **CSV-Driven Scripts (`Import-ADUsersFromCSV.ps1`, `New-ADGroupsFromCsv.ps1`, etc.):** Update the input CSV file path and ensure your CSV headers match the expected attributes (`SamAccountName`, `Path`, `GivenName`, `Surname`, `Password`, etc.).
2. **Distinguished Names (`New-ADTier0Group.ps1`, `Deploy-ADInfrastructure.ps1`, etc.):** Update the Distinguished Name (`DC=***,DC=***`) to match your lab domain.
3. **Email Reporting (`Get-ADHealthReport.ps1`):** Update `$smtphost`, `$from`, and `$to` with your mail relay details.

## Security Note

These scripts are intended for isolated sandbox labs. Never commit real CSV user files, plaintext passwords, or production domain credentials to version control.

