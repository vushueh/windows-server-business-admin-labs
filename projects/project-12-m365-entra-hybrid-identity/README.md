# Project 12 — Microsoft 365 and Entra Hybrid Identity

**Status:** ⬜ Planned (requires Projects 02, 05, 09, and 11 complete)
**Skill:** `/winserver-p12` — written when this project starts

## Objective

Connect the on-premises Chongong.local AD to Microsoft 365 via Entra Connect (formerly
Azure AD Connect). Add a custom UPN suffix aligned to your M365 domain, sync on-prem
users to cloud identities, and build a documented onboarding/offboarding workflow that
works in both on-prem AD and M365 simultaneously. Also document the Microsoft 365 admin
center, Entra admin center, license assignment, and Exchange/email readiness so this
family can later feed ServiceNow and business-service case studies.

**Why twelfth:** Hybrid identity requires a clean AD (P02), enforced UPNs (naming standards),
and automated provisioning scripts (P09). It feeds into the capstone (P13) because Entra-synced
groups control M365 license assignment and can be used in NPS/RADIUS conditional access.

## Portfolio Summary

**Situation:** On-prem AD and M365 are completely separate. Users have no cloud identity.
Onboarding requires two separate account creation steps. Password resets don't sync.
The lab has no hybrid identity foundation for M365-dependent projects.

**Task:** Deploy Entra Connect with Password Hash Sync, scope to standard users only,
enable password writeback, and update the provisioning scripts to manage both AD and M365
identity in a single workflow.

**Action:** _(completed when project runs)_

**Result:** _(completed when project runs)_

## How This Project Runs

**Where it runs:** WIN-DC02, an existing domain controller. Entra Connect is never installed on WIN-FS01. No new Windows Server is needed; see [One Shared Windows Server](../../shared-server/README.md).

### Part 1: Claude Prepares

- Check my Microsoft 365 licence, the domain name and the memory of WIN-DC02 before anything is installed.
- List every account and group that would be synced, and test the name changes in plan mode.

### Part 2: I Practise, With Claude Guiding

- I choose the tenant and the domain name, and I type the Microsoft sign-in myself.
- I install Entra Connect in staging mode, and read the list of changes before I let it run.
- I give a test person a licence and take it away again.

**My practical case:** On Monday a new person cannot sign in to Microsoft 365. The sync has stopped. I find the cause, start it again, and check that nothing was deleted.

Every step that changes a live system still waits for my yes. Before and after the work, the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects) shows that earlier projects still work.

## Environment Context

- On-prem domain: `Chongong.local` (not routable — cannot be used as M365 UPN)
- M365 UPN suffix target: `<yourbusiness>.com` (Leonel to choose at project start)
- Entra Connect server: WIN-DC02. This is a choice for my lab, not Microsoft's advice, and it needs its own approval. Microsoft treats it as a [Tier 0 system](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-install-prerequisites), like a domain controller. The main domain controller already does too much. A company would use a separate server
- Before installing: WIN-DC02 needs at least 6 GB of memory, the full desktop and a permanent licence. If it cannot meet this, the project stops at the design, which the queue allows
- Sync account: `svc-sync` if using a custom AD DS connector account; otherwise Entra Connect creates its own connector account
- M365 tenant: existing or new (Leonel to confirm at project start)
- Microsoft 365 admin center: users, groups, licenses, and billing/service health evidence
- Entra admin center: synced users, groups, sign-in/authentication method evidence
- Exchange admin center: mailbox/mail-flow evidence if the chosen license includes Exchange Online

## Hybrid Identity Architecture

```
On-Prem AD (Chongong.local)          Microsoft 365 / Entra
  leonel@Chongong.local   ──sync──▶  leonel@<yourbusiness>.com
  GG-Finance-Users        ──sync──▶  Entra group → M365 license assignment
  svc-sync or connector account ──auth──▶  Entra Connect sync service
```

## Key Design Decisions

| Decision | Choice | Reason |
|----------|--------|--------|
| UPN suffix | `<yourbusiness>.com` | Chongong.local is not internet-routable |
| Sync mode | Password Hash Sync (PHS) | Simplest for lab; no ADFS/PTA dependency |
| Scope filter | Sync `ManagedUsers`, and one new OU, `Groups\CloudGroups`, that holds only the licence groups | Exclude admin accounts (adm-*, srv-*, ws-*, svc-*) from cloud |
| License assignment | Group-based licensing | Entra group → license; not per-user manual |
| Password writeback | Enabled only after permissions are verified | Password reset in M365 writes back to on-prem AD |
| Admin-center evidence | Screenshot + notes per admin center | Keeps the portfolio readable for non-technical and technical readers |

## Phases

| # | Phase | Key Action |
|---|-------|------------|
| 1 | M365/Admin Center Verification | Confirm tenant exists, custom domain is verified, and admin centers are reachable |
| 2 | Add UPN Suffix to AD | Add `<yourbusiness>.com` UPN suffix to on-prem AD |
| 3 | Update User UPNs | Change all standard users from @Chongong.local to @<yourbusiness>.com |
| 4 | Prepare svc-sync | Verify svc-sync exists with minimum permissions for Entra Connect |
| 5 | Install Entra Connect | Custom install, select Password Hash Sync, scope to `ManagedUsers` and `CloudGroups`, start in staging mode |
| 6 | Initial Sync | Review pending adds/deletes, disable staging mode only after verification |
| 7 | Group-Based Licensing | Create Entra group → assign M365 license (E3 or Business) |
| 8 | Microsoft Admin Center Evidence | Document users, groups, licenses, service health, and Exchange/mailbox state if available |
| 9 | Password Writeback | Enable and test: reset password in M365 portal → confirm in AD |
| 10 | Onboarding Workflow | Update New-LabUser.ps1 (from P09) to set correct UPN suffix |
| 11 | Offboarding Workflow | Update Remove-LabUser.ps1: disable on-prem, then remove the licence group; disabling alone does not free the licence. Keep the account in a synced OU until its mail and files are handed over. Moving it to Quarantine takes it out of the sync, which deletes the cloud account |
| 12 | Break/Fix Exercise | Stop sync service → confirm sync failure → restore → re-sync |
| 13 | Document + Push | Sync config, UPN design, admin-center evidence, onboarding/offboarding runbook committed |

## Phase Detail

### Phase 2 — Add UPN Suffix
```powershell
# Add routable UPN suffix to AD forest
Get-ADForest | Set-ADForest -UPNSuffixes @{Add="<yourbusiness>.com"}

# Verify
(Get-ADForest).UPNSuffixes
```

### Phase 3 — Bulk UPN Update
```powershell
# Update all standard users in ManagedUsers OU to new UPN suffix
Get-ADUser -Filter * -SearchBase "OU=ManagedUsers,DC=Chongong,DC=local" |
  ForEach-Object {
    $NewUPN = "$($_.SamAccountName)@<yourbusiness>.com"
    Set-ADUser $_ -UserPrincipalName $NewUPN
    Write-Host "Updated $($_.SamAccountName) to $NewUPN"
  }
```

### Phase 5 — Entra Connect Sync Scope
```
Installation wizard settings:
  Authentication method: Password Hash Sync
  Connect to Entra: global admin credentials
  Sync scope: Domain and OU filtering → select OU=ManagedUsers and OU=CloudGroups,OU=Groups
    (excludes _Admin, ServiceAccounts and the admin groups in GlobalGroups from cloud sync)
  Optional features: Password writeback (enable)
  Staging mode: ON for first validation; turn OFF only after confirming no unexpected deletes/updates
```

### Phase 8 — Microsoft Admin Center Evidence
Capture plain-language evidence before writing any case study:

| Admin center | Evidence to capture |
|--------------|---------------------|
| Microsoft 365 admin center | Active users, groups, assigned licenses, service health |
| Entra admin center | Synced user source, synced groups, sync status, authentication methods |
| Exchange admin center | Mailbox created, accepted domain, mail-flow status, shared mailbox if licensed |
| Microsoft 365 Defender portal | Security baseline status if available in the tenant/license |

### Phase 11 — Break/Fix: Sync Failure
```powershell
# Simulate a reversible sync service outage without changing AD permissions.
Stop-Service ADSync
# Observe sync failure in Entra Connect Health / sync status.
Start-Service ADSync
Start-ADSyncSyncCycle -PolicyType Delta

# Verify sync healthy
Get-ADSyncScheduler | Select-Object LastSyncRunTime, NextSyncRunTime, SyncCycleEnabled
```

## Verification Commands

```powershell
# On-prem: confirm sync running
Get-ADSyncScheduler
Get-ADSyncConnectorStatistics -ConnectorName "Chongong.local"

# Confirm user synced to Entra (check Entra admin center or via MS Graph)
# https://entra.microsoft.com → Users → search for leonel

# Confirm password writeback working
# Reset leonel password in M365 admin center → login to WIN-WS01 with new password

# Confirm UPNs correct
Get-ADUser -Filter * -SearchBase "OU=ManagedUsers,DC=Chongong,DC=local" |
  Select-Object SamAccountName, UserPrincipalName
```
