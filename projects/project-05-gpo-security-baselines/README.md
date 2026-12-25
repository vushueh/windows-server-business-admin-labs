# Project 05 - Group Policy Security Baselines

**Queue:** Q031 | **Owner:** Windows Server Business Admin Labs | **Closed:** December 24, 2026, 10:26 a.m. Mountain (17:26 UTC) | **Status:** Complete with accepted deferrals | **Risk:** Live-gated

I accepted the reduced engineering scope, not a claim that every original test passed. My [accepted closeout and revival triggers](project-closeout.md) are the controlling record.

## Why This Matters

I wanted separate, verifiable account, server and workstation baselines without editing the two default domain policies. I also wanted to know which computers receive a policy and whether it can be removed safely.

## Portfolio Summary

**Situation:** The domain initially had only the two default policies.
**Task:** Build custom baselines, test in staged OUs, verify production links and retain evidence.
**Action:** I authored and tested account, audit, firewall, session and access-control policies. I fixed an initial audit-design problem, staged extra auditing and USB settings, then linked the accepted ten policies.
**Result:** I verified the ten links and both test computers' policy receipt; two defaults were unchanged on DC01. The USB policy is not linked. I accepted the specifically documented deferrals after an independent re-audit rather than mislabel incomplete tests as passed.

## How To Read This Project

- Start with the phase story and [accepted closeout](project-closeout.md).
- Technical readers: [staged tests, logs and exports](evidence/q031-staged-20261223/record.md), [AuditPlus and USB evidence](evidence/q031-plus-20261223/record.md), and the [independent audit](evidence/q031-staged-20261223/closeout-audit.md).
- Future operators: follow the verification and rollback boundaries below, not unattended live execution.

## My Test Boundary

I used a Windows Server 2022 evaluation member server and a Windows 10 evaluation client. The planned Windows 11 test platform was not qualified. I approved production linking only after staged work; that approval is not proof of receipt on other computers. The final read-only re-audit checked the live state on December 24, 10:21–10:23 a.m. Mountain. Test-state and technical exceptions are in the closeout; no additional live change is part of acceptance.

## Phase Status

| # | Phase | Status | Evidence or revival trigger (2026-12-24) |
|---|---|---|---|
| 1 | Audit Current GPO State | Complete | Historical two-DC audit and final DC01 readback. |
| 2 | GPO Backup | Complete | Default-policy backup comparisons and November 1 system-state catalog; no restore test. |
| 3 | Create Domain Account Policy GPO | Complete | Root order 1; retained 30-minute duration/observation instead of original 15. |
| 4 | Create Server Audit Policy GPO | Deferred - broader category coverage approved | Approve a revised per-role policy matrix; capture each target's existing audit settings; stage and prove remaining categories and negative cases. |
| 5 | Create Firewall Baseline GPO | Deferred - approved management-source design and client test endpoint available | Verify legitimate management access, restrict RDP source in a staged change and prove client blocking plus recovery. |
| 6 | Create Workstation Restriction GPOs | Complete (December 24, 2026, owner-accepted) | Screen lock, USB stick refusal and named-administrator removal proven on a real PC. Gaps are in the closeout. |
| 7 | Create Tier0 Logon Restriction GPO | Complete (December 24, 2026, owner-accepted) | A throwaway high-privilege account was refused at a real PC and over Remote Desktop. |
| 8 | Stage and Test | Deferred - qualified test targets, complete baselines and untouched control available | Capture full per-role baseline, prove all missing negative tests and exact rollback, including Windows 11 where in scope. |
| 9 | Link to Production OUs | Deferred - production endpoint receipt approved and endpoints online | Confirm actual effective policy on named production computers without forcing broad refresh. |
| 10 | Verify with gpresult | Complete (December 24, 2026, owner-accepted) | Real workstation `gpresult` and saved DC02 check. No real member server or per-setting readback was checked. |
| 11 | Document + Push | Complete | Evidence, exports, two scripts, qualified closeout and navigation; publication tracked by GitHub. |

Phases 4, 5, 8 and 9 retain their successful partial results; the remaining original work is deferred under my December 24 decision. The original negative-test and proven-rollback completion gate is not represented as passed.

**Later on December 24:** a [test-computer-only batch](evidence/q031-batch-20261224/record.md) closed some deferred tests (full auditing, client blocking, named-admin removal, batch rollback, DC02 check) and found that the client writes no firewall drop log. A [firewall log folder fix](evidence/q031-batch-20261224/record.md#firewall-log-fix) was then tested and linked to the Workstations OU as `P05-WS-FirewallLogFolder`, making eleven custom links. Phase statuses were unchanged by that batch.

**Real computer:** a physical Windows 11 PC [received the workstation policies](evidence/q031-real-pc-20261224/record.md).

<img src="evidence/screenshots/p05-phase10-real-pc-logon-notice.png" alt="Authorized Use Only sign-in notice on the real PC" width="900">

The same PC [locked after being left idle](evidence/q031-real-pc-20261224/record.md#screen-lock-phase-6-one-part) (600-second policy value).

A real USB stick was [refused on that PC](evidence/q031-real-pc-20261224/record.md#usb-block-phase-6-one-part) during a temporary test; USB remains unlinked.

A planted test administrator was [removed on that PC](evidence/q031-real-pc-20261224/record.md#administrator-removal-phase-6-one-part) by a temporary policy.

Remote Desktop on that PC is now [limited to my management computers](evidence/q031-real-pc-20261224/record.md#remote-desktop-source-restriction-phase-5-one-part) by `P05-WS-RdpSource`.

## Phase 1 - Audit Current GPO State

I audited existing policies, their links, permissions, inheritance and account settings before authoring anything. The historical audit covered 19 OUs and the two original policies; the [read-only re-audit](project-closeout.md#final-read-only-verification) confirms the latest DC01 state and explains the DC02 verification limit. I retained sanitized text as the audit proof because it is the meaningful configuration evidence.

## Phase 2 - GPO Backup

I backed up the default GPOs and completed a PDC system-state backup on November 1. A later check reported that the default-policy backup sets match live SYSVOL files; the [audit](evidence/q031-staged-20261223/closeout-audit.md) records that comparison. Backup payloads remain private, no restore was performed, and I approved the December 23 tests without a fresh VM backup or checkpoint. I use text rather than screenshots of private backup content.

## Phase 3 - Create Domain Account Policy GPO

I linked a custom account policy at the domain root, at order 1, rather than editing the defaults. I kept the existing 14-character minimum, complexity, history of 24 and five-attempt threshold with 30-minute duration and observation. The [account policy export](evidence/q031-staged-20261223/gpo-reports/P05-Domain-AccountPolicy.xml) and [closeout](project-closeout.md) preserve the original 15-minute difference as an accepted stronger existing value.

### Account policy proof

<p><strong>Proof:</strong> The existing screenshot illustrates the custom account policy settings.</p>

<img src="evidence/screenshots/p05-phase3-account-policy.png" alt="Custom account policy settings" width="900">

## Phase 4 - Create Server Audit Policy GPO

I used Advanced Audit Policy Configuration and verified process creation on the staged server. My first design disabled unlisted categories, so I corrected it to include baseline categories, then added File Share, Removable Storage and Sensitive Privilege Use with AuditPlus. [Server staged evidence](evidence/q031-plus-20261223/record.md) and [test-server receipt](evidence/q031-plus-20261223/srv-3-production.txt) show the additions, not full original category coverage.

### Audit policy proof

<p><strong>Proof:</strong> This screenshot shows the authored baseline, not every category or every production endpoint.</p>

<img src="evidence/screenshots/p05-phase4-server-audit-plus-policy.png" alt="Server AuditPlus settings report" width="900">

## Phase 5 - Create Firewall Baseline GPO

I set all profiles to enabled with inbound block and dropped-packet logging, retaining local rules to avoid unplanned management lockout. The [server log](evidence/q031-staged-20261223/srv-1-firewall-log.txt) records the blocked TCP probe. Source-restricted RDP and a client block test remain outside the proven scope.

### Firewall policy proof

<p><strong>Proof:</strong> This screenshot shows the firewall policy settings; actual server block evidence is the linked log.</p>

<img src="evidence/screenshots/p05-phase5-firewall-policy.png" alt="Workstation firewall policy settings" width="900">

## Phase 6 - Create Workstation Restriction GPOs

I verified the 600-second inactivity setting, sign-in notice and addition of the workstation-administration group, without removing existing members. I built and staged a removable-storage block, observed the deny values, then removed the staging link and observed the values absent. The [USB test](evidence/q031-plus-20261223/record.md) did not use a real device; I did not prove a timed lock or remove unauthorized administrators, and USB is not linked.

### Workstation policy proof

<p><strong>Proof:</strong> This screenshot shows configured session settings; a timed lock was not observed.</p>

<img src="evidence/screenshots/p05-phase6-session-security-policy.png" alt="Session security settings report" width="900">

### USB policy proof

<p><strong>Proof:</strong> This screenshot shows authored USB settings, not a physically rejected device.</p>

<img src="evidence/screenshots/p05-phase6-usb-block-policy.png" alt="USB block settings report" width="900">

## Phase 7 - Create Tier0 Logon Restriction GPO

I added the Tier 0 group to both local and Remote Desktop deny rights while preserving the observed Guest entry. The [export](evidence/q031-staged-20261223/gpo-reports/P05-WS-Tier0LogonDeny.xml) and [client report](evidence/q031-staged-20261223/ws-2-applied.txt) show those settings, not an actual refused logon. The behavioral test requires a controlled non-production identity and recovery route.

### Deny-right proof

<p><strong>Proof:</strong> This screenshot shows the configured deny rights rather than a refused sign-in.</p>

<img src="evidence/screenshots/p05-phase7-tier0-deny-policy.png" alt="Tier 0 deny rights settings report" width="900">

## Phase 8 - Stage and Test

I compared the before, applied and rollback results on both isolated test targets. The [original staged record](evidence/q031-staged-20261223/record.md) proves the captured settings, but the first client baseline contained only nine audit subcategories and no untouched control was used. I cannot independently reproduce an exact full first-era server comparison from the retained reports either. The later [AuditPlus server before](evidence/q031-plus-20261223/srv-0-before.txt) and [rollback](evidence/q031-plus-20261223/srv-2-rollback.txt) match exactly; that is narrower proof, not retroactive proof of every earlier result.

### Staged sign-in proof

<p><strong>Proof:</strong> The notice screenshot illustrates the staged settings; the Phase 9 copy has identical bytes and is not independent proof.</p>

<img src="evidence/screenshots/p05-phase8-client-logon-notice-applied.png" alt="Stage test client sign-in notice" width="900">

## Phase 9 - Link to Production OUs

I linked eight policies first, then the two AuditPlus policies at order 1 on their respective parent OUs. The [final link and cleanup record](evidence/q031-plus-20261223/final-state-production.txt) and [final re-audit](project-closeout.md#final-read-only-verification) document ten custom links, USB unlinked and both test VMs off. I separately fixed a stale DC01 route and DNS records during the project under an approved change; the [diagnosis and evidence](../../docs/dc01-vlan40-route-diagnosis-20261223.md) retain that history. Only the test endpoints' receipt is evidenced, and the identical notice image is not counted as an additional screenshot. The configuration readback is the meaningful evidence here.

## Phase 10 - Verify with gpresult

I retained actual text results for both test endpoints and the PDC, plus [server HTML](evidence/q031-staged-20261223/srv-6-gpresult.html) and [client HTML after rollback](evidence/q031-plus-20261223/ws-3-gpresult-after-rollback.html). The [test server](evidence/q031-plus-20261223/srv-3-production.txt) and [test client](evidence/q031-plus-20261223/ws-4-production.txt) received AuditPlus through the production-parent link arrangement. Later on December 24, a [real Windows 11 PC](evidence/q031-real-pc-20261224/record.md) received the workstation policies and the [DC02 check](evidence/q031-batch-20261224/dc02-check.txt) was saved. I accepted the phase as Complete without a real member server or per-setting readback.

### Resultant policy proof

<p><strong>Proof:</strong> This screenshot illustrates the test server's HTML Group Policy result.</p>

<img src="evidence/screenshots/p05-phase10-server-gpresult-html.png" alt="Server HTML Group Policy result" width="900">

## Phase 11 - Document + Push

I kept the [staged exports](evidence/q031-staged-20261223/gpo-reports/), the [plus exports](evidence/q031-plus-20261223/gpo-reports/), the [authoring](scripts/New-P05StagedPolicies.ps1) and [state capture](scripts/Get-P05EffectiveState.ps1) scripts, and the [accepted closeout](project-closeout.md). I used the independent re-audit to correct claims and document exceptions rather than changing the lab again. Documentation-only work is evidenced by the content and publication records.

## What I Proved

- Ten links and the intended DC01 policy configuration, including unchanged default policies, were verified in the final read-only review.
- Staged application and captured rollback behavior, plus later exact AuditPlus server rollback, are retained. The original full rollback and behavioral negative tests are not universal proof.
- Test server and test client received the AuditPlus policies; USB remains isolated and unlinked. The latest test-state and cleanup checks are in the closeout.
- Initial audit design and route/DNS failures were identified and corrected. A real workstation and DC02 were checked later on December 24; a real member server was not.

## Technical Evidence

| Evidence | What it supports |
|---|---|
| [Accepted closeout](project-closeout.md) | Owner decision, final re-audit, limits and revival triggers |
| [Initial staged run](evidence/q031-staged-20261223/record.md) | Before, applied, fault, rollback and original eight links |
| [Plus staged and production-link test](evidence/q031-plus-20261223/record.md) | New audit policies, isolated USB test, two added links |
| [Independent audit and follow-up](evidence/q031-staged-20261223/closeout-audit.md) | Comparison with original scope; supersession and remaining limits |
| [DC01 route and DNS fix](../../docs/dc01-vlan40-route-diagnosis-20261223.md) | Separately approved operational repair |

## How We Worked Together

### My Input And How I Helped

I approved the scoped live work, production links and later the reduced-scope closeout on December 24 at 10:26 a.m. Mountain. I accepted the documented untested requirements as deferred, not as completed tests.

### What Codex Did And How

Codex developed and reviewed the implementation and evidence plan, independently checked the closeout against the original requirements and checked live read-only state. The [audit and closeout](evidence/q031-staged-20261223/closeout-audit.md) record the evidence limits, including the earlier misleading status.

### What Claude Did And How

Claude Code operated the staged live work, corrected the first audit design, applied the approved production links and documented the resulting evidence. The [test records](evidence/q031-staged-20261223/record.md) and [follow-up](evidence/q031-plus-20261223/record.md) retain the results.

### How We Communicated And Completed The Project

I gave explicit approvals for the live windows and the final decision in chat. The agents reconciled the technical records with the independent verification and published the accepted documentation. No successor work was authorized by that reconciliation.

### Pushback And How We Resolved It

The independent review found that several original requirements had been narrowed and should not be labeled Complete. I accepted the known reduced scope after reviewing the corrections and requested closure. I preserved those gaps with named revival triggers rather than silently declaring them tested.

## Reproduce Or Re-Verify

Use an authorized domain-reader context. Read-only checks include `Get-GPO -All`, `Get-GPInheritance` for the domain root and server/workstation OUs, `Get-ADDefaultDomainPasswordPolicy`, and `Get-GPOReport -ReportType Xml`. On an already authorized eligible test endpoint, the retained reports use `gpresult /r /scope computer` and `auditpol /get /category:*`. Do not start an off VM, force policy refresh, alter user rights or unlink GPOs under this read-only path. Use the [current rollback boundary](project-closeout.md#rollback-and-revival) and obtain a separate change-window approval before any mutation.

## What Happens Next

I closed Q031 with accepted deferrals. Q032 - File Server, NTFS, and Access Governance is the immediate planned successor in the [authoritative queue](https://github.com/vushueh/family-projects-ai-playbook/blob/main/docs/homelab-goals.yaml). This handoff does not start or authorize Q032.
