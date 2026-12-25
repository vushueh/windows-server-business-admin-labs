# Project 05 - Group Policy Security Baselines

- **Status:** Complete with owner-accepted exceptions and one deferred phase; closed December 24, 2026 (Mountain time).
- **Project / Queue ID:** P05 / Q031
- **Owner:** Windows Server Business Admin Labs
- **Scope:** Domain account security, server and workstation Group Policy, isolated Windows Server 2022 and Windows 10 tests, and one real Windows 11 workstation.
- **Risk:** Live-gated. Any future change requires a separate approved window.
- **Result:** Ten of eleven phases completed; Phase 9's member-server receipt and effective settings remain deferred. [Detailed closeout and limits](project-closeout.md).

## Why This Matters

I wanted a repeatable way to secure Windows computers without configuring every one by hand. Group Policy lets me apply a set of rules to the appropriate organizational unit (OU), a folder-like grouping of computers in Active Directory. I also wanted to prove what those rules actually did, without editing the two default domain policies or risking my working domain.

## Portfolio Summary

**Situation:** My domain had its two default policies but lacked separate, testable security baselines for accounts, servers and workstations.

**Task:** Build custom policies, test their application, rejection behavior and rollback, and retain evidence of the result.

**Action:** I staged the policies on dedicated test machines; corrected audit coverage and a missing firewall log; deployed approved links; and tested selected behaviors on a real Windows 11 PC.

**Result:** The December 24 closeout and later work record twelve custom active links. The two default policies were unchanged at the independent readback. I observed the real PC receiving policies, locking while idle, denying one USB device and refusing a disposable high-privilege user's sign-ins. I accepted the remaining technical limits rather than calling untested requirements passes.

## How To Read This Project

| Reader | Start here |
|---|---|
| Hiring manager or non-technical reader | [Portfolio Summary](#portfolio-summary), [What I Proved](#what-i-proved) |
| Technical reviewer | [Phase Status](#phase-status), [Technical Evidence](#technical-evidence), [closeout exceptions](project-closeout.md#scope-and-evidence-reconciliation) |
| Future operator | [Reproduce Or Re-Verify](#reproduce-or-re-verify), [rollback boundary](project-closeout.md#rollback-and-revival) |

## My Test Boundary

I first used isolated Windows Server 2022 and Windows 10 test computers, not my domain controllers' operating systems as disposable test subjects. Later, I ran specifically approved tests on one real Windows 11 domain PC. The temporary USB-block and named-account cleanup policies were limited to that PC and unlinked afterward; the one-PC Remote Desktop source restriction remains linked. No real Windows member server was available for receipt testing.

My December 24 closure was an owner-accepted reduction of the original technical gate. I did not authorize additional live work by closing the project. Backup payloads and older recovery notes stay private. Evidence is dated; configuration, application and observed behavior are different kinds of proof.

## Phase Status

| # | Phase | Status |
|---:|---|---|
| 1 | Audit Current GPO State | Complete |
| 2 | GPO Backup | Complete |
| 3 | Create Domain Account Policy GPO | Complete |
| 4 | Create Server Audit Policy GPO | Complete |
| 5 | Create Firewall Baseline GPO | Complete |
| 6 | Create Workstation Restriction GPOs | Complete |
| 7 | Create Tier0 Logon Restriction GPO | Complete |
| 8 | Stage and Test | Complete |
| 9 | Link to Production OUs | Deferred - re-verify receipt and effective settings when a real Windows member server joins the domain |
| 10 | Verify with gpresult | Complete |
| 11 | Document + Push | Complete |

The accepted limits for all phases are in [the closeout](project-closeout.md#scope-and-evidence-reconciliation).

## Phase 1 - Audit Current GPO State

I recorded the existing GPOs, links, permissions and account settings before modifying anything. The [dated independent readback](project-closeout.md#final-read-only-verification) compares the protected configuration and documents what could not be reproduced from the original replica check. A later [DC02 report](evidence/q031-batch-20261224/dc02-check.txt) records 16 policy files and matching links at that time, before two additional production links. I used text evidence for the topology and policy inventory rather than displaying sensitive administrative screens.

## Phase 2 - GPO Backup

Before linking new policies, I documented the existing backup sets for both default GPOs and the November 1 system-state backup catalog. The [backup comparison](evidence/q031-staged-20261223/closeout-audit.md#closed-in-this-follow-up) records that the default-policy backup payloads matched live SYSVOL. I did not perform a restore or make a new December 23 snapshot. Backup payloads are private; a sanitized text summary is the appropriate evidence.

## Phase 3 - Create Domain Account Policy GPO

I linked a custom account policy at the domain root ahead of the original default policy. The [policy export](evidence/q031-staged-20261223/gpo-reports/P05-Domain-AccountPolicy.xml) records the 14-character minimum, complexity requirement, history of 24 passwords, five failed attempts and 30-minute lockout and observation window. I kept the existing 30-minute values rather than weakening them to the originally proposed 15 minutes.

### Custom account policy

<p><strong>Proof:</strong> The policy report shows the configured password and lockout values.</p>

<img src="evidence/screenshots/p05-phase3-account-policy.png" alt="Custom account policy settings" width="900">

## Phase 4 - Create Server Audit Policy GPO

My first audit design risked turning off categories I had not listed. I corrected it and added AuditPlus to retain the base settings while covering more events. I tested the full available audit set on the test computers and separately [tested six additional server categories](phase4-server-audit-draft.md). Four additional categories produced an event; Plug and Play did not, and Other Logon/Logoff was not tested. A failed password sign-in was also not tested. The six added categories remain unlinked in production, as the [test and exact rollback](evidence/q031-p4-20261224/test-output.txt) show.

### Server AuditPlus settings

<p><strong>Proof:</strong> The staged policy report shows selected advanced audit settings, not proof of every event or production receipt.</p>

<img src="evidence/screenshots/p05-phase4-server-audit-plus-policy.png" alt="Staged server AuditPlus settings" width="900">

## Phase 5 - Create Firewall Baseline GPO

I enabled the Windows firewall for all profiles, blocked unsolicited inbound connections and enabled drop logging. In the [test batch](evidence/q031-batch-20261224/record.md), the client blocked the disallowed probe while allowing the comparison port, but the log initially did not exist. I tested a [startup-script fix](evidence/q031-batch-20261224/record.md#firewall-log-fix) for the log folder and later linked it to Workstations. On one real PC, I used a [filtered Remote Desktop source rule](evidence/q031-real-pc-20261224/record.md#remote-desktop-source-restriction-phase-5-one-part) and observed both a refused and an allowed TCP connection. That rule does not restrict member servers, does not distinguish individual Tailscale devices behind the allowed router, and its rollback and UDP behavior were not tested. Local firewall rule merging remains enabled.

### Workstation firewall configuration

<p><strong>Proof:</strong> The exported settings show enabled profiles, inbound blocking and dropped-packet logging; the linked record proves tested blocking and log behavior.</p>

<img src="evidence/screenshots/p05-phase5-firewall-policy.png" alt="Workstation firewall policy settings" width="900">

## Phase 6 - Create Workstation Restriction GPOs

I linked a sign-in notice and a configured 600-second inactivity lock. On the real PC I observed it lock while idle, but did not measure the exact time. I tested one USB stick under `P05-WS-UsbBlock` and [removed a planted, disabled administrator account](evidence/q031-real-pc-20261224/record.md#administrator-removal-phase-6-one-part) while preserving the four other local administrators. Both temporary test links were removed and filters restored; the original administrator-group policy remains linked. USB access restored by my observation after updating and restarting, but no recovery screenshot, USB audit event or phone/camera/optical-media test was retained. This was not a sweep for unknown administrators.

### Idle lock on Windows 11

<p><strong>Proof:</strong> The real PC displayed its lock screen during the idle test; the exact elapsed time was not measured.</p>

<img src="evidence/screenshots/p05-phase6-real-pc-lock-screen.png" alt="Real PC lock screen on December 24" width="900">

### USB read refused

<p><strong>Proof:</strong> Opening the tested removable drive was denied while the single-PC policy was applied.</p>

<img src="evidence/screenshots/p05-phase6-real-pc-usb-denied.png" alt="USB drive access denied" width="900">

The [full real-PC record](evidence/q031-real-pc-20261224/record.md#usb-block-phase-6-one-part) retains the update, administrator-removal and cleanup screenshots.

## Phase 7 - Create Tier0 Logon Restriction GPO

I configured workstation deny rights for the high-privilege test group, then tried a disposable account at the local sign-in screen and over Remote Desktop. Both attempts were refused while my usual account remained usable. The [real-PC record](evidence/q031-real-pc-20261224/record.md#refused-high-privilege-sign-in-phase-7-local-part) documents cleanup of the remote desktop group membership and that the temporary account was subsequently disabled. I did not test every administrator or every workstation.

### Local sign-in refused

<p><strong>Proof:</strong> The test account's local sign-in attempt was rejected.</p>

<img src="evidence/screenshots/p05-phase7-real-pc-tier0-refused.png" alt="Local sign-in method not allowed" width="900">

### Remote Desktop sign-in refused

<p><strong>Proof:</strong> The disposable group member was denied the right to sign in remotely.</p>

<img src="evidence/screenshots/p05-phase7-real-pc-rdp-refused.png" alt="Remote Desktop sign-in denied" width="900">

## Phase 8 - Stage and Test

I captured the policy settings on both test machines, blocked inheritance on their staging OUs, collected the without-policy state and restored inheritance. The [later remove-and-restore record](evidence/q031-p8-20261224/record.md) shows identical restored setting captures and an unchanged server control during the client test. This does not reconstruct the first-era pre-project state; blocking inheritance also removed the default policy. The added workstation administrator group and firewall log folder remained after removal, and the one-PC RDP and USB policies were not part of this test. I preserved the original incomplete rollback evidence rather than replacing it with the later result.

### Earlier test-client sign-in notice

<p><strong>Proof:</strong> This earlier screenshot shows the notice while the test client received its staged policy; the later text comparisons provide the actual remove-and-restore proof.</p>

<img src="evidence/screenshots/p05-phase8-client-logon-notice-applied.png" alt="Staged test-client authorized-use notice" width="900">

## Phase 9 - Link to Production OUs

I linked the approved custom policies at the domain root and in the Servers and Workstations OUs. The [independent link readback](project-closeout.md#final-read-only-verification) documents ten initial links, and the [later work](project-closeout.md#later-work-on-december-24) accounts for two additional workstation links. A real Windows 11 PC received the eight applicable policies at its 5:59 p.m. Mountain capture; the later single-PC RDP restriction has its own behavior record. The real-member-server half has no corresponding receipt or effective-settings evidence. The older Phase 9 image duplicates the Phase 8 notice, so I rely on the [dated text evidence](evidence/q031-real-pc-20261224/gpresult-computer.txt), not a duplicate screenshot.

## Phase 10 - Verify with gpresult

I used `gpresult` to check which policies a computer received, and retained reports from the test computers and the real PC. The [real-workstation computer report](evidence/q031-real-pc-20261224/gpresult-computer.txt) lists eight custom policies at that dated observation; the [test-server HTML](evidence/q031-staged-20261223/srv-6-gpresult.html) shows resulting policy settings. I also retained the dated DC02 comparison separately; it is not a new full-replica check after all twelve links. The real PC had no complete before-and-after per-setting capture, and no real member server was checked.

### Sign-in notice on the real PC

<p><strong>Proof:</strong> The real Windows 11 workstation displayed the authorized-use notice after restart.</p>

<img src="evidence/screenshots/p05-phase10-real-pc-logon-notice.png" alt="Authorized use notice on the real PC" width="900">

### Firewall log exists on the real PC

<p><strong>Proof:</strong> The file-existence check returned true; this does not establish that the startup fix created the file or that a real-PC drop was logged.</p>

<img src="evidence/screenshots/p05-phase10-real-pc-firewall-log-true.png" alt="Firewall log existence result true" width="900">

The [real-PC record](evidence/q031-real-pc-20261224/record.md) and [historical audit](evidence/q031-staged-20261223/closeout-audit.md) retain the other reports and images.

## Phase 11 - Document + Push

I retained the [original GPO exports](evidence/q031-staged-20261223/gpo-reports/), [expanded exports](evidence/q031-plus-20261223/gpo-reports/), [authoring script](scripts/New-P05StagedPolicies.ps1) and [effective-state capture script](scripts/Get-P05EffectiveState.ps1). I reconciled the evidence and owner decisions in the [closeout](project-closeout.md), keeping later evidence distinct from the original audit. This phase is documentation-only; the repository and linked records are the proof.

## What I Proved

| Test or result | Evidence and boundary |
|---|---|
| Default GPOs preserved | Dated independent DC01 readback; later saved 16-policy DC02 comparison before additional links. |
| Custom account baseline | 14 characters, complexity, history 24; five attempts, 30-minute lockout and reset window. |
| Logging and firewall | Test machines blocked disallowed traffic; the client log-folder fix yielded recorded drops. On one real PC the log file existed, and the filtered TCP RDP test refused an unauthorized source and permitted an allowed one. |
| Workstation restrictions | Real-PC notice, idle lock, one USB read denial and one named-admin removal observed. USB/admin cleanup were test-only; idle timing was not measured. |
| High-privilege separation | Disposable group member refused local and RDP sign-in; ordinary operator access remained usable. |
| Rollback and cleanup | Both test machines' later with/restored setting captures matched; server control unchanged during client test. Persistent group and folder require separate rollback decisions. Both test VMs were reported off after testing. |
| Production receipt | One real Windows 11 workstation observed; no real Windows member server or fleet-wide per-setting verification. |

The twelve custom links and ten completed phases reflect the retained accepted scope, not a universal claim that every endpoint or original technical requirement passed.

## Technical Evidence

| Record | Purpose |
|---|---|
| [Final closeout](project-closeout.md) | Dated verification, exact scope and accepted limits |
| [First staged run](evidence/q031-staged-20261223/record.md) and [AuditPlus run](evidence/q031-plus-20261223/record.md) | Initial staged policies and results |
| [Independent audit](evidence/q031-staged-20261223/closeout-audit.md) | Historical review objections and original gaps |
| [Follow-up test batch](evidence/q031-batch-20261224/record.md) | Audit coverage, client firewall blocking, rollback, DC02 snapshot and folder fix |
| [Further server audit tests](phase4-server-audit-draft.md) | Four event proofs, two gaps and exact audit-setting rollback |
| [Real Windows 11 PC record](evidence/q031-real-pc-20261224/record.md) | Receipt, lock, USB denial, administrator removal, denied sign-ins, and RDP source restriction |
| [Later remove-and-restore record](evidence/q031-p8-20261224/record.md) | Both test machines, control, persistence and limitations |
| [GPO authoring](scripts/New-P05StagedPolicies.ps1), [effective-state capture](scripts/Get-P05EffectiveState.ps1), [firewall log folder](scripts/Set-FirewallLogFolder.ps1) | Retained scripts |
| [DC01 route and DNS diagnosis](../../docs/dc01-vlan40-route-diagnosis-20261223.md) | Separately approved repair affecting reachability, not a new Q031 policy |

## How We Worked Together

### My Input And How I Helped

I approved the scoped test and production links, performed the real-PC tests and captured screenshots. I decided which remaining limits to accept and explicitly directed project closure on December 24.

### What Codex Did And How

Codex planned and independently reviewed the implementation and first closeout, compared the policy exports and live link readback, and challenged claims that did not have sufficient evidence. See the [independent audit](evidence/q031-staged-20261223/closeout-audit.md) and [read-only verification](project-closeout.md#final-read-only-verification).

### What Claude Did And How

Claude Code conducted the staged work and follow-up tests, corrected the audit design and firewall log folder, and guided my real-PC tests. I kept the [staged records](evidence/q031-staged-20261223/record.md) and [later real-PC record](evidence/q031-real-pc-20261224/record.md).

### How We Communicated And Completed The Project

I issued scoped approvals in chat; the agents captured and reviewed the results in the dated evidence. The [closeout](project-closeout.md) reconciles the initial acceptance with the additional same-day tests and makes the remaining limits explicit.

### Pushback And How We Resolved It

The first completion claim was challenged because several original negative tests, rollback details and production receipt checks were missing. I accepted the reduced scope with those gaps visible and completed more tests later that day. I did not turn missing evidence into a pass.

## Reproduce Or Re-Verify

1. Read the [closeout and accepted limits](project-closeout.md#scope-and-evidence-reconciliation) before making any change. Preserve the default policies and obtain a separate approved change window, verified backups and recovery access for any testing that changes live settings.
2. For read-only verification, compare the current GPO links, order and settings with the [original reports](evidence/q031-staged-20261223/gpo-reports/) and [later exports](evidence/q031-plus-20261223/gpo-reports/). Check the [dated DC02 report](evidence/q031-batch-20261224/dc02-check.txt) only as historical evidence.
3. Use a suitable isolated test endpoint. Follow the [staged workflow](evidence/q031-staged-20261223/record.md), [test batch](evidence/q031-batch-20261224/record.md) and [state-capture script](scripts/Get-P05EffectiveState.ps1), with `gpresult` and actual positive/negative tests. Verify the applicable current settings, not only policy names.
4. If a future approved rollback is needed, first capture exact before-state values and membership. Use the [twelve-link rollback boundary](project-closeout.md#rollback-and-revival); unlink only the approved custom scope and restore persistent differences deliberately. Verify access and cleanup afterward. No automatic rollback or production mutation is authorized by this README.

## What Happens Next

Q031 is closed. The accepted Phase 9 trigger is a real Windows member server joining the domain, at which point its receipt and effective settings can be re-verified in a separately approved scope.

Q032 - File Server, NTFS, and Access Governance is the immediate successor, still planned and unstarted in the [authoritative queue](https://github.com/vushueh/family-projects-ai-playbook/blob/main/docs/homelab-goals.yaml). This handoff does not start or authorize Q032.
