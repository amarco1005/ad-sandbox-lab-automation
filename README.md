# Active Directory Sandbox Lab Automation

A collection of PowerShell scripts created for my **Active Directory sandbox lab environment**, where I built and managed **3,500 user accounts**, nested Organizational Units (OUs), and security groups. All environment-specific values, email addresses, domains, and personal identifiers have been scrubbed and replaced with `***`.

## Prerequisites

- Windows Server or RSAT with the **ActiveDirectory** PowerShell module installed
- Domain Administrator or delegated OU/Group creation permissions (for provisioning scripts)
- `dcdiag` utility available in `PATH` (for the health monitoring script)

## Scripts Overview

| Script | Description |
| :--- | :--- |
| `scripts/Import-ADUsersFromCSV.ps1` | Bulk-imports AD user accounts from a CSV file using parameter splatting, checking for existing `SamAccountName` entries before creation. |
| `scripts/New-ADTier0Group.ps1` | Creates a Global Security Group (`Tier 0 Computers`) inside a nested Tier 0 OU hierarchy with structured error handling. |
| `scripts/Get-ADHealthReport.ps1` | Runs Ping, Netlogon/NTDS/DNS service checks, and `dcdiag` tests across all Domain Controllers in the forest, outputs `.\ADReport.htm`, and emails the report via SMTP. |

## Before Running

Replace all `***` placeholders with your lab environment values:

1. **`Import-ADUsersFromCSV.ps1`**: Update the CSV file path. Ensure your CSV includes columns matching the splatted attributes (`SamAccountName`, `Path`, `GivenName`, `Surname`, `Password`, etc.).
2. **`New-ADTier0Group.ps1`**: Update the Distinguished Name (`DC=*****,DC=***`) to match your lab domain.
3. **`Get-ADHealthReport.ps1`**: Update `$smtphost`, `$from`, and `$to` with your mail relay details.

## Security Note

These scripts are intended for **isolated sandbox labs**. Never commit real CSV user files, plaintext passwords, or production domain credentials to version control.
