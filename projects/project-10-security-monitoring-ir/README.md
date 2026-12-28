# Project 10 — Security Monitoring and Incident Response

**Status:** ⬜ Planned (requires Projects 05 and 09 complete)
**Skill:** `/winserver-p10` — written when this project starts

## Objective

Deploy Windows Event Forwarding (WEF) to centralize security logs from all servers.
Collect them on WIN-FS01, and use Wazuh agents to send AD and Windows telemetry to the
Wazuh SIEM (in the Blue Team homelab). Build and execute incident response playbooks
for account lockout and privilege escalation scenarios.

**Why tenth:** GPO audit policy (P05) and the full server fleet (P06–P09) must exist
before centralized event collection makes sense. Security monitoring is the feedback
loop that proves every security control from P01–P09 actually works.

## Portfolio Summary

**Situation:** Security events are generated (audit policy in P05) but not collected
centrally, not forwarded to SIEM, and no IR playbooks exist. A lockout or privilege
escalation would require manual log hunting across multiple servers.

**Task:** Deploy WEF to centralize logs, connect Wazuh agent for SIEM integration,
and build + test IR playbooks for the two most common AD security incidents.

**Action:** _(completed when project runs)_

**Result:** _(completed when project runs)_

## How This Project Runs

**Where it runs:** WIN-FS01 collects the events. WIN-WS01 is used for the tests. No new Windows Server is needed; see [One Shared Windows Server](../../shared-server/README.md).

### Part 1: Claude Prepares

- Read what is logged today and how fast the logs grow, and set size limits.
- Write the subscription and the policy, and test the collector on the throwaway copy.
- Prepare a test account and both playbooks.

### Part 2: I Practise, With Claude Guiding

- I turn on the collector and watch the first events arrive from the domain controllers.
- I build the two saved views: lockouts and group changes.
- I follow the lockout playbook from start to finish.

**My practical case:** Somebody phones: "my account is locked again." I find which computer keeps sending the old password, decide whether it is an attack or a forgotten phone, fix it and write the incident report.

Every step that changes a live system still waits for my yes. Before and after the work, the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects) shows that earlier projects still work.

## Environment Context

- Log source servers: WIN-PRQD8TJG04M (PDC), WIN-DC02, WIN-FS01, WIN-WS01
- WEF collector: WIN-FS01. The logs then survive if a domain controller is the machine in trouble
- Read on December 28, 2026: a Wazuh agent already runs on WIN-PRQD8TJG04M. Phase 6 checks it and adds the missing computers
- Collected events are kept on the log disk, not on the disk with the shares
- Wazuh SIEM: existing Wazuh server in Blue Team family (cross-family integration)
- Key event IDs to capture first: 4624, 4625, 4634, 4648, 4740, 4728, 4732, 4756, 7045, 4697
- Telemetry expansion after baseline: process creation 4688 with command line, PowerShell 4103/4104, and optional Sysmon on WIN-WS01 before wider rollout

## Critical Windows Event IDs

| Event ID | Meaning | Why It Matters |
|----------|---------|---------------|
| 4624 | Successful logon | Baseline — all logons |
| 4625 | Failed logon | Brute force indicator |
| 4634 | Logoff | Session duration tracking |
| 4648 | Explicit credential logon | Pass-the-hash indicator |
| 4740 | Account lockout | Operational + security |
| 4728/4732/4756 | Group membership change | Privilege escalation indicator |
| 7045 | New service installed | Malware persistence indicator |
| 4697 | Service installed via SCM | Same — different logging path |
| 4688 | Process creation | Shows what executed; stronger when command-line logging is enabled |
| 4103/4104 | PowerShell module/script block logging | Shows suspicious PowerShell use and admin automation evidence |

## Optional Sysmon Pilot

Sysmon should start on WIN-WS01 only. Do not roll it across servers until the
event volume is understood in Wazuh.

| Sysmon event | Meaning | Use in this lab |
|--------------|---------|-----------------|
| 1 | Process creation | Suspicious command execution and admin-script evidence |
| 3 | Network connection | Workstation-to-server and workstation-to-internet visibility |
| 11 | File created | Simple malware/dropper and script-write scenarios |
| 22 | DNS query | Domain lookup evidence for SOC case studies |

## Phases

| # | Phase | Key Action |
|---|-------|------------|
| 1 | Audit Current Event Collection | Document what is logged today, where, and for how long |
| 2 | Configure WEF Subscriptions | Create source-initiated subscriptions. Allow both `Domain Computers` and `Domain Controllers`, or the two DCs are left out |
| 3 | Configure WEF GPO | Push WinRM and WEF settings by a new GPO to both DCs, WIN-FS01 and WIN-WS01. Let `NETWORK SERVICE` read the Security log on each |
| 4 | Verify Event Forwarding | Confirm events from each of the four computers appear in Windows Logs\Forwarded Events |
| 5 | Custom Event Views | Build saved event viewer queries for key security event IDs |
| 6 | Wazuh Agent Install | Check the agent on WIN-PRQD8TJG04M, then add WIN-DC02, WIN-FS01 and WIN-WS01 |
| 7 | Wazuh AD Rules | Confirm Wazuh receives and alerts on 4740, 4728, 4625 events |
| 8 | Account Lockout IR Playbook | Write and execute step-by-step: detect → identify source → remediate |
| 9 | Privilege Escalation IR Playbook | Write and execute: detect group change → investigate → remediate |
| 10 | Process and PowerShell Logging | Enable 4688 command-line logging and PowerShell 4103/4104 through staged GPO |
| 11 | Sysmon Pilot on WIN-WS01 | Install Sysmon on the controlled client first, then verify event volume in Wazuh |
| 12 | Windows Defender Review | Audit Defender status across all servers. ASR rules in watch-only mode on WIN-WS01; the rest belongs to Q039 |
| 13 | Document + Push | Playbooks committed, Wazuh dashboard screenshot, STAR summary |

## Phase Detail

### Phase 2 — WEF Subscription (Source-Initiated)
```powershell
# On the collector (WIN-FS01): initialize the collector service, then create the subscription.
# If nothing arrives, check the URL permissions. On newer servers WinRM and the collector run
# separately, and both need access: https://learn.microsoft.com/en-us/troubleshoot/windows-server/admin-development/events-not-forwarded-by-windows-server-collector
wecutil qc /q:true

# wecutil cs expects a path to a subscription XML file, not inline XML.
wecutil cs C:\Projects\P10\SecurityEvents.xml
# SecurityEvents.xml defines:
#   SubscriptionType: SourceInitiated
#   EventFilter: Security log IDs 4624,4625,4634,4648,4688,4740,4728,4732,4756,4697
#                System log ID 7045
#   DeliveryMode: Push (minimize latency)
```

### Phase 10 — Process and PowerShell Logging
```
GPO: Servers-AuditPolicy / Workstations-AuditPolicy
Computer Configuration -> Policies -> Administrative Templates -> System -> Audit Process Creation:
  Include command line in process creation events: Enabled

Computer Configuration -> Policies -> Administrative Templates -> Windows Components -> Windows PowerShell:
  Turn on PowerShell Script Block Logging: Enabled
  Turn on PowerShell Module Logging: Enabled
```

### Phase 3 — WEF GPO Settings
```
Computer Configuration → Policies → Administrative Templates → Windows Components →
Event Forwarding → Configure target Subscription Manager:
  Server=http://WIN-FS01.Chongong.local:5985/wsman/SubscriptionManager/WEC,Refresh=60

Computer Configuration → Policies → Administrative Templates → Windows Components →
Event Log Service → Security → Configure log access:
  O:BAG:SYD:(A;;0xf0005;;;SY)(A;;0x5;;;BA)(A;;0x1;;;S-1-5-32-573)
```

### Phase 8 — Account Lockout IR Playbook
```
Step 1: Detection
  - Event 4740 fires — account locked out
  - Run: Get-ADUser <username> -Properties LockedOut, BadLogonCount, BadPasswordTime

Step 2: Identify Source
  - Find Event 4625 (failed logons) for same account in last 30 minutes
  - Get-WinEvent -FilterHashtable @{LogName='Security';Id=4625} |
      Where-Object {$_.Properties[5].Value -eq '<username>'}
  - Check Caller Computer Name from event data

Step 3: Determine if Malicious
  - Known device? Known location? Expected time?
  - Check 4648 (explicit credential use) from same source

Step 4: Remediate
  - If benign: Unlock-ADAccount -Identity <username>; inform user
  - If suspicious: Disable-ADAccount, quarantine source machine, escalate

Step 5: Document
  - Write incident summary: who, what, when, where, action taken
```

## Verification Commands

```powershell
# WEF working — forwarded events appearing
Get-WinEvent -LogName "ForwardedEvents" -MaxEvents 20 |
  Select-Object TimeCreated, Id, Message | Format-Table -Wrap

# Wazuh agent status
Get-Service -Name WazuhSvc -ComputerName WIN-PRQD8TJG04M, WIN-DC02, WIN-FS01, WIN-WS01

# Trigger test lockout with a dedicated enabled test account, not P01 testuser
# if P01 already disabled/quarantined that account.
if (-not (Get-ADUser -Filter "SamAccountName -eq 'test-lockout-p10'")) {
  New-ADUser -Name "test-lockout-p10" -SamAccountName "test-lockout-p10" `
    -Path "OU=Quarantine,DC=Chongong,DC=local" -Enabled $true `
    -AccountPassword (Read-Host -AsSecureString "Temporary password for test-lockout-p10")
}

1..6 | ForEach-Object {
  net use \\WIN-PRQD8TJG04M\IPC$ /user:CHONGONG\test-lockout-p10 badpassword 2>&1
  net use \\WIN-PRQD8TJG04M\IPC$ /delete 2>&1
}
# Confirm Event 4740 appears in Security log and ForwardedEvents
Get-WinEvent -FilterHashtable @{LogName='Security';Id=4740} -MaxEvents 5
```
