# Project 05 - Group Policy Security Baselines

**Queue:** Q031 | **Owner:** Windows Server Business Admin Labs | **Closed:** December 24, 2026 | **Status:** Complete with accepted deferrals | **Risk:** Live-gated

Ten of the eleven phases are Complete. Phase 9 is Deferred until a real Windows member server joins the domain. The [closeout](project-closeout.md) lists every accepted gap.

## In Plain Words

Group Policy lets me write a rule once on the domain controller, and every computer in the chosen folder follows it. I built security rules this way, tried them on test machines, then on one real Windows 11 PC.

| Rule | What it does | Did I see it work on the real PC? | Still applied? |
|---|---|---|---|
| Sign-in notice | Shows "Authorized Use Only" before sign-in | Yes | Yes |
| Screen lock | 10-minute idle lock setting | Yes, it locked (I did not time it) | Yes |
| Firewall | Blocks unrequested connections and keeps a log | The log exists; blocking was tested on test machines | Yes |
| High-privilege sign-in block | Stops members of `GG-Tier0-Admins` signing in to workstations | Yes, at the screen and over Remote Desktop | Yes |
| Remote Desktop limit | Only my management computers may connect | Yes | Yes, on that one PC |
| USB block | Refuses USB sticks | Yes | **No**, test only |
| Admin cleanup | Removes one named account from the administrators | Yes | **No**, test only |

## What I Did On The Real PC

**1. The PC received the policies.** After a restart the sign-in notice appeared ([policy list](evidence/q031-real-pc-20261224/gpresult-computer.txt)).

<img src="evidence/screenshots/p05-phase10-real-pc-logon-notice.png" alt="Authorized Use Only sign-in notice on the real PC" width="900">

The firewall log file existed:

<img src="evidence/screenshots/p05-phase10-real-pc-firewall-log-true.png" alt="Result line reading firewall log: True" width="900">

**2. The screen locked by itself** after I left it alone.

<img src="evidence/screenshots/p05-phase6-real-pc-lock-screen.png" alt="Lock screen showing 6:19, Thursday December 24" width="900">

**3. A USB stick was refused.** I linked the USB policy to this PC only, updated policy, restarted and plugged in a stick.

<img src="evidence/screenshots/p05-phase6-real-pc-usb-gpupdate.png" alt="Policy update completed on the real PC" width="900">

<img src="evidence/screenshots/p05-phase6-real-pc-usb-denied.png" alt="D drive is not accessible, access is denied" width="702">

**4. An extra administrator was removed.** I added a disabled test account to the administrators:

<img src="evidence/screenshots/p05-phase6-real-pc-admin-added.png" alt="Test account q031-learner added to local Administrators" width="900">

I limited the cleanup policy to this one PC:

<img src="evidence/screenshots/p05-phase6-real-pc-admin-cleanup-choose-pc.png" alt="Choosing the one computer in security filtering" width="900">

<img src="evidence/screenshots/p05-phase6-real-pc-admin-cleanup-filtered.png" alt="Security filtering showing only the real PC" width="900">

Then I linked it to the Workstations folder:

<img src="evidence/screenshots/p05-phase6-real-pc-admin-cleanup-select-gpo.png" alt="Selecting the test policy to link" width="900">

<img src="evidence/screenshots/p05-phase6-real-pc-admin-cleanup-linked.png" alt="Test policy linked to Workstations" width="900">

After a policy update the test account was gone:

<img src="evidence/screenshots/p05-phase6-real-pc-admin-removed.png" alt="Administrators list before and after the policy update" width="900">

I removed the link and put the filter back:

<img src="evidence/screenshots/p05-phase6-real-pc-admin-cleanup-unlinked.png" alt="No links and Authenticated Users in security filtering" width="900">

**5. A high-privilege account was refused.** I made a throwaway account and put it in the high-privilege group:

<img src="evidence/screenshots/p05-phase7-real-pc-t0-test-create.png" alt="Creating the throwaway account t0-test" width="440">

<img src="evidence/screenshots/p05-phase7-real-pc-t0-test-group.png" alt="Adding t0-test to GG-Tier0-Admins" width="900">

It could not sign in at the PC:

<img src="evidence/screenshots/p05-phase7-real-pc-tier0-refused.png" alt="The sign-in method is not allowed" width="900">

Or over Remote Desktop:

<img src="evidence/screenshots/p05-phase7-real-pc-rdp-refused.png" alt="Remote Desktop sign-in refused" width="900">

I disabled the account afterwards.

**6. Remote Desktop only from my computers.** I tested it with a refused and an allowed source ([record](evidence/q031-real-pc-20261224/record.md#remote-desktop-source-restriction-phase-5-one-part)).

## Why This Matters

I wanted separate, checkable rules for accounts, servers and workstations without editing the two default domain policies. I also wanted to know which computers receive a rule and whether it can be taken back safely.

## Portfolio Summary

**Situation:** The domain had only its two default policies.
**Task:** Build my own security rules, test them safely and keep proof.
**Action:** I wrote the policies, tested them on two test machines, linked them, then checked behavior on a real Windows 11 PC.
**Result:** Twelve custom policy links are in place and the two default policies are unchanged. Ten phases are Complete. The server half of Phase 9 is still to be proven.

## Phase Status

| # | Phase | Status | What it means |
|---|---|---|---|
| 1 | Audit Current GPO State | Complete | Recorded what existed first. |
| 2 | GPO Backup | Complete | Backed up the default policies; no restore test. |
| 3 | Create Domain Account Policy GPO | Complete | Password and lockout rules. |
| 4 | Create Server Audit Policy GPO | Complete (accepted by me) | Linked for servers; confirmed on the test server only. |
| 5 | Create Firewall Baseline GPO | Complete (accepted by me) | Firewall on, logged, Remote Desktop limited on one PC. |
| 6 | Create Workstation Restriction GPOs | Complete (accepted by me) | Screen lock, USB and administrator tests. |
| 7 | Create Tier0 Logon Restriction GPO | Complete (accepted by me) | A `GG-Tier0-Admins` member was refused. |
| 8 | Stage and Test | Complete (accepted by me) | Policies removed and restored on test machines. |
| 9 | Link to Production OUs | **Deferred** | PC half done. Waiting for a real Windows member server. |
| 10 | Verify with gpresult | Complete (accepted by me) | Confirmed what a real PC receives. |
| 11 | Document + Push | Complete | This record. |

## Phase 1 - Audit Current GPO State

I recorded the existing policies, links, permissions and account settings before changing anything ([closeout readback](project-closeout.md#final-read-only-verification)).

## Phase 2 - GPO Backup

I backed up the two default policies and took a system-state backup of the domain controller. I did not run a restore. The backup files are private.

## Phase 3 - Create Domain Account Policy GPO

I linked my own account policy instead of editing the default: 14-character complex passwords, 24 remembered, lockout after 5 tries for 30 minutes ([export](evidence/q031-staged-20261223/gpo-reports/P05-Domain-AccountPolicy.xml)).

<img src="evidence/screenshots/p05-phase3-account-policy.png" alt="Custom account policy settings" width="900">

## Phase 4 - Create Server Audit Policy GPO

My first design accidentally switched off categories I had not listed, so I corrected it. I linked a baseline and an add-on (AuditPlus). Later I tested [six more categories](phase4-server-audit-draft.md) on the test server: four produced an event, two did not or could not be tested, and none of the six is linked in production.

<img src="evidence/screenshots/p05-phase4-server-audit-policy.png" alt="Server audit policy settings report" width="900">

<img src="evidence/screenshots/p05-phase4-server-audit-plus-policy.png" alt="Server AuditPlus settings report" width="900">

## Phase 5 - Create Firewall Baseline GPO

The firewall is on for all profiles, blocks incoming connections and logs what it drops. Workstations wrote no log at first because a folder was missing; `P05-WS-FirewallLogFolder` [fixed that](evidence/q031-batch-20261224/record.md#firewall-log-fix). On one real PC, `P05-WS-RdpSource` limits Remote Desktop to my management computers. Member servers have no such limit, and any Tailscale device routed through Proxmox can reach the sign-in screen.

<img src="evidence/screenshots/p05-phase5-firewall-policy.png" alt="Workstation firewall policy settings" width="900">

## Phase 6 - Create Workstation Restriction GPOs

The screen lock and sign-in notice are linked. The USB block and admin cleanup were proven on the real PC (pictures above) and then unlinked. Not tested: phones, cameras, discs and a USB audit event.

<img src="evidence/screenshots/p05-phase6-session-security-policy.png" alt="Session security settings report" width="900">

<img src="evidence/screenshots/p05-phase6-usb-block-policy.png" alt="USB block settings report" width="900">

<img src="evidence/screenshots/p05-phase6-local-admins-policy.png" alt="Local administrators settings report" width="900">

## Phase 7 - Create Tier0 Logon Restriction GPO

Members of `GG-Tier0-Admins` are denied both local and Remote Desktop sign-in on workstations. Other administrators outside that group are not blocked by this rule. A throwaway member of the group was refused both ways (pictures above).

<img src="evidence/screenshots/p05-phase7-tier0-deny-policy.png" alt="Tier 0 deny rights settings report" width="900">

## Phase 8 - Stage and Test

On the two test machines I captured settings with the policies, removed them, captured again and put them back. The restored settings were identical ([record](evidence/q031-p8-20261224/record.md)). Two things stay behind after removal: the workstation admin group and the firewall log folder.

The earlier test-client screenshots, with the notice applied and after rollback:

<img src="evidence/screenshots/p05-phase8-client-logon-notice-applied.png" alt="Test client sign-in notice" width="900">

<img src="evidence/screenshots/p05-phase8-client-signin-after-rollback.png" alt="Test client sign-in screen after rollback" width="900">

## Phase 9 - Link to Production OUs

The policies are linked to the real folders and a real Windows 11 PC received them. No real Windows member server exists yet, so the server half is Deferred. This older test-client image is identical to the Phase 8 one and is not separate proof.

<img src="evidence/screenshots/p05-phase9-client-logon-notice-production.png" alt="Test client notice after production linking" width="900">

## Phase 10 - Verify with gpresult

`gpresult` lists which policies a computer received. I saved it for the real PC ([output](evidence/q031-real-pc-20261224/gpresult-computer.txt)), the test machines and the second domain controller ([check](evidence/q031-batch-20261224/dc02-check.txt)). I did not read back every setting on the real PC.

<img src="evidence/screenshots/p05-phase10-server-gpresult-html.png" alt="Test server Group Policy result" width="900">

<img src="evidence/screenshots/p05-phase10-client-gpresult-html.png" alt="Test client Group Policy result" width="900">

## Phase 11 - Document + Push

The [exports](evidence/q031-staged-20261223/gpo-reports/), [add-on exports](evidence/q031-plus-20261223/gpo-reports/) and scripts ([authoring](scripts/New-P05StagedPolicies.ps1), [state capture](scripts/Get-P05EffectiveState.ps1), [log folder](scripts/Set-FirewallLogFolder.ps1)) are kept here with the [closeout](project-closeout.md).

## Test Boundary

The test machines ran Windows Server 2022 and Windows 10. The real PC ran Windows 11. One real PC is not every computer.

## Technical Evidence

| Evidence | What it supports |
|---|---|
| [Closeout](project-closeout.md) | Decisions, limits and what is left |
| [Real PC record](evidence/q031-real-pc-20261224/record.md) | Every real-PC test |
| [Follow-up test batch](evidence/q031-batch-20261224/record.md) | Full auditing, blocking, admin removal, rollback, DC02 |
| [Six more audit categories](phase4-server-audit-draft.md) | Server audit test |
| [Remove and restore](evidence/q031-p8-20261224/record.md) | Phase 8 |
| [First staged run](evidence/q031-staged-20261223/record.md) and [add-on run](evidence/q031-plus-20261223/record.md) | Original testing and linking |
| [Independent audit](evidence/q031-staged-20261223/closeout-audit.md) | Why the first closeout was corrected |
| [DC01 route and DNS fix](../../docs/dc01-vlan40-route-diagnosis-20261223.md) | A separately approved repair |

## Undoing It

Capture current links and settings first and get a change approval. There are twelve custom links, including `P05-WS-FirewallLogFolder` and `P05-WS-RdpSource`. Unlink only the custom policies, never the default ones. Some things stay behind and must be undone by hand. See the [rollback boundary](project-closeout.md#rollback-and-revival).

## How We Worked Together

### My Input And How I Helped

I approved each live change, ran the real-PC steps, took the screenshots and decided which phases to accept.

### What Codex Did And How

Codex planned and reviewed the first implementation and independently checked the first closeout against the original requirements.

### What Claude Did And How

Claude Code ran the staged work, fixed the audit design and the firewall log, built the follow-up tests, guided me on the real PC and wrote up the results.

### How We Communicated And Completed The Project

I gave approvals in chat. Results and corrections were recorded in the evidence linked above.

### Pushback And How We Resolved It

A review found the first "Complete" label overstated the testing. I accepted it, kept the gaps visible and later tested most of them.

## What Happens Next

Revisit Phase 9 when a real Windows member server joins the domain. Q032 - File Server, NTFS, and Access Governance is next in the [queue](https://github.com/vushueh/family-projects-ai-playbook/blob/main/docs/homelab-goals.yaml); this does not start it.
