# Project 09 — PowerShell Administration Platform and Windows Admin Center

**Status:** ⬜ Planned (requires Projects 02–08 complete)
**Skill:** `/winserver-p09` — written when this project starts

## Objective

Build a repeatable PowerShell administration platform for the Chongong.local environment.
Deploy Windows Admin Center (WAC) as the central browser-based management GUI.
Write production-quality scripts for user provisioning, AD reporting, stale account cleanup,
and Hyper-V inventory — then schedule them as automated tasks.

**Why ninth:** By Project 09, all infrastructure exists (AD, DNS, DHCP, GPO, file server,
Hyper-V). This project automates the day-to-day admin tasks and provides a unified management
experience via Windows Admin Center — the skill that ties everything together.

## Portfolio Summary

**Situation:** All infrastructure is running but administration is entirely manual with no
scripts, no WAC GUI, no scheduled reporting, and no documented provisioning/offboarding process.
Each admin task requires someone to remember the correct commands.

**Task:** Build a PowerShell script library for all routine admin tasks, deploy Windows Admin
Center as the unified management GUI, and schedule automated reports so account hygiene is
maintained without manual effort.

**Action:** _(completed when project runs)_

**Result:** _(completed when project runs)_

## How This Project Runs

**Where it runs:** WIN-FS01, the shared server. No new Windows Server is needed; see [One Shared Windows Server](../../shared-server/README.md).

### Part 1: Claude Prepares

- Give WIN-FS01 more memory, processors and a log disk first; see [Before More Is Added](../../shared-server/README.md#before-more-is-added).
- Write the scripts and test them against the domain in read-only or plan mode.
- Prepare Windows Admin Center and the plan for moving it off the domain controller, where a copy runs today.

### Part 2: I Practise, With Claude Guiding

- I install Windows Admin Center on WIN-FS01 and decide who may use it.
- I create a test person with the script, then remove their access with the other one.
- I schedule the weekly report and read the first result.

**My practical case:** Monday's report shows an account nobody has used for months. I find out whose it is, disable it safely, and prove that nothing else stopped working.

Every step that changes a live system still waits for my yes. Before and after the work, the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects) shows that earlier projects still work.

## Environment Context

- Script library location: `C:\Projects\P09\` on WIN-FS01. The two jobs that must run elsewhere, VM inventory and system state backup, run on the host itself
- WAC target: WIN-FS01, HTTPS port 6516. Microsoft does not support it on a domain controller
- Read on December 28, 2026: a WAC service already runs on WIN-PRQD8TJG04M. It is removed in this project, after the new one works and with its own approval
- WAC manages: WIN-FS01 and WIN-WS01. The domain controllers are left out, so that no Tier 0 sign-in passes through the file server
- PowerShell remoting: enabled for srv-leonel (Tier1) and adm-leonel (Tier0) only

## Windows Admin Center — Phase 1 and 2

WAC is folded into this project as the management GUI layer over all the PowerShell work.

### What WAC Manages in This Lab

| WAC Feature | What It Controls |
|-------------|-----------------|
| Server Manager | WIN-FS01, WIN-WS01 |
| Virtual Machines | Not here. The host is a domain controller, so its VMs stay in Hyper-V Manager |
| Active Directory (extension) | Not here. AD work uses the scripts and the admin tools |
| Storage | WIN-FS01 shares, volumes, FSRM |
| Firewall | Review and manage Windows Firewall rules |
| Events | Centralized event log viewer across all managed servers |
| PowerShell | Remote PowerShell sessions directly from browser |

## Script Library

| Script | Purpose | Schedule |
|--------|---------|----------|
| New-LabUser.ps1 | Provision user: AD account, correct OU, group memberships, home folder | Manual |
| Remove-LabUser.ps1 | Offboard: disable, move to Quarantine OU, remove groups, rename. The move is a separate switch, because P12 must be able to delay it | Manual |
| Get-StaleAccounts.ps1 | Report: users not logged in >30 days | Weekly |
| Get-ADGroupReport.ps1 | Report: all group memberships, nested groups flattened | Weekly |
| Get-VMInventory.ps1 | Report: all Hyper-V VMs, state, resources, uptime. Runs on the Hyper-V host | Daily |
| Get-DHCPLeaseReport.ps1 | Report: all active DHCP leases with hostname and MAC | Daily |
| Get-ADPasswordExpiry.ps1 | Report: users with passwords expiring in next 14 days | Weekly |
| Backup-ADSystemState.ps1 | Start a one-time system state backup. Runs on the domain controller. The schedule belongs to P11 | Manual |

## Phases

| # | Phase | Key Action |
|---|-------|------------|
| 1 | Install Windows Admin Center | WAC on WIN-FS01, port 6516. Then remove the old copy from WIN-PRQD8TJG04M |
| 2 | Configure WAC Access | Add all managed servers; restrict WAC access to GG-ServerAdmins |
| 3 | Verify WAC Management | Confirm WAC can manage shares, view event logs, open PS sessions |
| 4 | PowerShell Remoting Setup | Test WinRM to WIN-FS01 and WIN-WS01 |
| 5 | Write New-LabUser.ps1 | Provision script with OU placement, group membership, home folder |
| 6 | Write Remove-LabUser.ps1 | Offboarding script: disable, quarantine OU, group removal |
| 7 | Write Reporting Scripts | StaleAccounts, GroupReport, VMInventory, DHCPLeases, PasswordExpiry |
| 8 | Write Backup-ADSystemState.ps1 | System state backup wrapper for P11 integration |
| 9 | Test All Scripts | Run each script, review output, fix errors |
| 10 | Schedule Automated Tasks | Create scheduled tasks for daily/weekly scripts |
| 11 | Script Library Organization | Folder structure, README, version headers in each script |
| 12 | Document + Push | Script library committed, WAC config documented, STAR summary |

## Phase Detail

### Phase 1 — WAC Install

1. On WIN-FS01, save the result of the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects).
2. Start the installer and choose port **6516**. Ports 80 and 443 stay free.
3. Choose a certificate. The one the installer makes [expires after 60 days](https://learn.microsoft.com/en-us/windows-server/manage/windows-admin-center/deploy/install), so it is only for the first test.
4. Open `https://WIN-FS01:6516` from my PC.
5. Run the server check again. The installer can touch remote management, which other projects use.

### Phase 2 — WAC RBAC
```powershell
# Restrict WAC gateway access to GG-ServerAdmins
# WAC Settings → Access → Gateway access → select GG-ServerAdmins
# Users get role based on AD group — WAC Administrator vs WAC Reader
```

### Phase 5 — New-LabUser.ps1 (skeleton)
```powershell
param(
  [string]$FirstName,
  [string]$LastName,
  [string]$Department,   # Finance, HR, IT, Management, Sales
  [string]$Title,
  [string]$Manager
)
$Username = $FirstName.ToLower()
$UPN = "$Username@Chongong.local"
$OU = "OU=$Department,OU=ManagedUsers,DC=Chongong,DC=local"

New-ADUser -Name "$FirstName $LastName" -SamAccountName $Username -UserPrincipalName $UPN `
  -Path $OU -Department $Department -Title $Title -Manager $Manager `
  -AccountPassword (Read-Host -AsSecureString "Password") -Enabled $true

# Add to department global group
Add-ADGroupMember -Identity "GG-$Department-Users" -Members $Username

Write-Host "Created $Username in $OU and added to GG-$Department-Users"
```

### Phase 10 — Scheduled Tasks
```powershell
# svc-reports may only read. A backup account has too much power to be stored on a member server.
# Q038 replaces it with a managed account (gMSA), so no password is stored at all.
$Credential = Get-Credential "CHONGONG\svc-reports"
$Action = New-ScheduledTaskAction -Execute "powershell.exe" `
  -Argument "-NonInteractive -File C:\Projects\P09\Get-StaleAccounts.ps1 -OutputPath E:\Reports\P09\"
$Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At "07:00"
Register-ScheduledTask -TaskName "P09 Weekly stale accounts" -Action $Action `
  -Trigger $Trigger -RunLevel Limited -User $Credential.UserName `
  -Password $Credential.GetNetworkCredential().Password
```

## Verification Commands

```powershell
# WAC accessible
Invoke-WebRequest -Uri "https://WIN-FS01:6516" -UseDefaultCredentials

# WinRM connectivity to all managed servers
'WIN-FS01','WIN-WS01' | ForEach-Object { Test-WSMan -ComputerName $_ }

# Scheduled tasks registered
Get-ScheduledTask | Where-Object TaskName -like "*Stale*" | Select-Object TaskName, State

# Creates a real test account. Add a -WhatIf option to the script in Phase 5 and use that first.
.\New-LabUser.ps1 -FirstName "Test" -LastName "User" -Department IT -Title "Test Account"
```
