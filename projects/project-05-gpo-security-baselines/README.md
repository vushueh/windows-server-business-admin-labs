# Project 05 — Group Policy Security Baselines

**Status:** Delivered with reduced scope on December 24, 2026 (lab-clock date); awaiting my acceptance of the gaps in the [closeout audit](evidence/q031-staged-20261223/closeout-audit.md).

## Why This Matters

I wanted separate, verifiable account, server and workstation policies without editing the two default domain policies, and proof that the right computer receives the right settings and that they can be taken off again.

## Portfolio Summary

**Situation:** The domain had only the two default policies. **Task:** Build a custom baseline, test it on staged computers, link it to production and verify with gpresult. **Action:** I authored the policies, tested them on a member server and a Windows 10 client, rolled them back, then linked them to the production OUs and domain root. **Result:** Ten custom policy links are in place, both test computers received the audit additions, a USB block is built but not linked, and the default policies are unchanged. Testing also caught an audit design flaw that would have switched off other auditing, including Network Policy Server.

**Follow-up, fixed the same day:** the test client on VLAN 40 could not reach the primary domain controller. A stale route caused it; see the [diagnosis and fix](../../docs/dc01-vlan40-route-diagnosis-20261223.md).

## Phase Status

| # | Phase | Status | Proof or limit |
|---|---|---|---|
|1|Audit Current GPO State|Complete|Both DCs, OUs, inheritance and account values audited (November 2026).|
|2|GPO Backup|Complete|Both default policies and PDC system state backed up (November 1). Payloads are private; no restore was performed.|
|3|Create Domain Account Policy GPO|Complete|Linked at the root; effective values unchanged.|
|4|Create Server Audit Policy GPO|In Progress|Selected categories linked in production, including the later additions; not all original categories.|
|5|Create Firewall Baseline GPO|In Progress|No Remote Desktop source restriction. Blocked-port logging seen on the server, not captured on the client.|
|6|Create Workstation Restriction GPOs|In Progress|USB block tested as settings only and not linked; no administrator removal. Lock limit, notice and local administrators verified; the lock itself not timed.|
|7|Create Tier0 Logon Restriction GPO|In Progress|Deny rights verified as settings; a refused logon not exercised.|
|8|Stage and Test|In Progress|Apply and rollback on both test computers; original client audit state not fully captured and no untouched control.|
|9|Link to Production OUs|In Progress|Ten links; receipt checked on the two test computers only.|
|10|Verify with gpresult|In Progress|Text from server, client and PDC; HTML from both test computers; nothing from production.|
|11|Document + Push|Complete|This README, the test record and policy exports.|

## Policies

| Policy | Linked to |
|---|---|
|P05-Domain-AccountPolicy|Domain root, order 1|
|P05-SRV-AuditPlus, P05-SRV-Audit, P05-SRV-Firewall|ManagedComputers\Servers|
|P05-WS-AuditPlus, P05-WS-Audit, P05-WS-Firewall, P05-WS-SessionSecurity, P05-WS-LocalAdministrators, P05-WS-Tier0LogonDeny|ManagedComputers\Workstations|
|P05-WS-UsbBlock|Not linked|

The Windows Firewall policy keeps local rules, so existing management access still works.

## Phases 1 and 2: audit and backup

I read back every link and permission on both domain controllers and backed up the defaults before authoring anything. On December 23 I chose to run the live tests without new backups or VM checkpoints.

## Phase 3: account policy

Password length 14, complexity, history 24, lockout after 5 attempts for 30 minutes.

<img src="evidence/screenshots/p05-phase3-account-policy.png" alt="Account policy settings and root link" width="900">

## Phase 4: audit

Each audit policy carries the Windows default categories plus the additions, because an applied audit policy turns off every category it does not list. The later [AuditPlus policies](evidence/q031-plus-20261223/record.md) add Removable Storage and Sensitive Privilege Use, plus File Share on servers.

<img src="evidence/screenshots/p05-phase4-server-audit-policy.png" alt="Server audit policy settings" width="900">

## Phase 5: firewall

All profiles on, inbound blocked, dropped packets logged.

<img src="evidence/screenshots/p05-phase5-firewall-policy.png" alt="Workstation firewall policy settings" width="900">

## Phase 6: workstation restrictions

Ten-minute inactivity lock, logon notice, and `GG-WorkstationAdmins` added to local Administrators. No existing member is removed. A removable-storage block was built and tested later, but it is not linked.

<img src="evidence/screenshots/p05-phase6-session-security-policy.png" alt="Lock limit and logon notice settings" width="900">

<img src="evidence/screenshots/p05-phase6-local-admins-policy.png" alt="Local administrators preference" width="900">

## Phase 7: Tier 0 logon restriction

`GG-Tier0-Admins` is denied local and Remote Desktop logon on workstations; the existing Guest entry is preserved.

<img src="evidence/screenshots/p05-phase7-tier0-deny-policy.png" alt="Deny logon rights" width="900">

## Phases 8 to 10: test, link, verify

The [test record](evidence/q031-staged-20261223/record.md) has the before, applied and rollback results, the production links, what was not tested and how to roll back.

## Phase 11: exports and re-verification

Policy exports are in [gpo-reports](evidence/q031-staged-20261223/gpo-reports/). Scripts: [authoring](scripts/New-P05StagedPolicies.ps1), [state capture](scripts/Get-P05EffectiveState.ps1).

```powershell
Get-GPInheritance -Target "OU=Workstations,OU=ManagedComputers,DC=Chongong,DC=local"
Get-ADDefaultDomainPasswordPolicy
gpresult /r /scope computer
auditpol /get /category:*
```

## How We Worked Together

Leonel set the scope and approved the production links. Claude Code ran the live work and wrote the documentation; Codex reviewed the authoring script.
