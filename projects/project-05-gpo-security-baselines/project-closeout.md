# Project Closeout - Project 05: Group Policy Security Baselines (Q031)

**Repo:** windows-server-business-admin-labs | **Closed:** December 24, 2026, 10:26 a.m. Mountain (17:26 UTC) | **Closed by:** Leonel's explicit owner acceptance, documented by Codex
**Disposition:** Complete with accepted deferrals. I accepted the reduced scope in chat and directed documentation and closure. This is not a claim that the original eleven-phase project passed every test, that its original completion gate was met, or that every production endpoint is protected by the new policies. No new live work was authorized by the closeout.

## Scope and evidence reconciliation

| Phase | Accepted disposition and retained proof | Unmet portion / revival trigger |
|---|---|---|
| 1 Audit Current GPO State | Complete: historical audit and DC01 readback, dated local audit retained privately. | Independent DC02 check remains a limitation of Phase 10. |
| 2 GPO Backup | Complete: both default-policy backup sets were documented as matching live SYSVOL; November 1 system-state catalog. | Restore not run or claimed; payloads private. No additional December 23 VM snapshot or backup was made under my approval. |
| 3 Create Domain Account Policy GPO | Complete: root order 1, password length 14, complexity on, history 24, lockout 5, duration/observation 30 minutes. | Original 15-minute duration/observation intentionally superseded by acceptance of the existing stronger 30-minute values. |
| 4 Create Server Audit Policy GPO | Complete, accepted by me later on December 24: the linked baseline and AuditPlus, plus [a tested list of six more categories](phase4-server-audit-draft.md) with exact rollback. | Accepted gaps: no event proof for Plug and Play or Other Logon/Logoff; no failed password sign-in test; the six additions are not linked in production. |
| 5 Create Firewall Baseline GPO | Complete, accepted by me later on December 24: [client blocking](evidence/q031-batch-20261224/record.md), [drop log fix](evidence/q031-batch-20261224/record.md#firewall-log-fix) and [Remote Desktop source restriction on a real PC](evidence/q031-real-pc-20261224/record.md#remote-desktop-source-restriction-phase-5-one-part). | Accepted gaps: member servers have no source restriction; any Tailscale device using the Proxmox route can reach the sign-in screen; removing the restriction was not exercised. |
| 6 Create Workstation Restriction GPOs | Complete, accepted by me later on December 24: [screen lock, USB refusal and administrator removal on a real PC](evidence/q031-real-pc-20261224/record.md). Approved workstation administrators: `Administrator`, `Chongong`, `Domain Admins`, `GG-WorkstationAdmins`. | Accepted gaps: removal is of a named account only and its policy is not linked; no USB audit event; phones, cameras and optical media not tested; USB block not linked. |
| 7 Create Tier0 Logon Restriction GPO | Complete, accepted by me later on December 24: [local and Remote Desktop refusal on a real PC](evidence/q031-real-pc-20261224/record.md). The test account was disabled later the same day. | Accepted limit: deny-right holders that existed before were not captured on every computer. |
| 8 Stage and Test | Complete, accepted by me later on December 24: [remove-and-restore test on both test machines](evidence/q031-p8-20261224/record.md) with identical restored settings and a server control. | Accepted limits: Windows 10 client, not 11; "without" is no inherited policy, not the pre-project state; the workstation admin group and firewall log folder stay after removal; one-PC policies not included. |
| 9 Link to Production OUs | Deferred. Production links exist and [a real Windows 11 PC received the workstation policies](evidence/q031-real-pc-20261224/record.md) (December 24). | Only the server half remains: when a real Windows member server joins the domain, capture its receipt and effective settings. No before-and-after comparison was captured for the real PC. |
| 10 Verify with gpresult | Complete, accepted by me later on December 24: [real workstation `gpresult`](evidence/q031-real-pc-20261224/record.md), [saved DC02 check](evidence/q031-batch-20261224/dc02-check.txt), and the earlier test and PDC reports. | Accepted exceptions: no real member server and no per-setting readback on the real PC. |
| 11 Document + Push | Complete: story, exact evidence, summaries, exports and authored scripts; scoped GitHub documentation publication authorized. | Publication status is verified from the merge records, not from an inferred push. |

All deferred work is owner-held until a new explicit scope decision, before any live action. It is not removed from the project history; later work must not claim these tests were already passed. Each trigger above is specific to the deferred evidence and does not itself authorize changes.

## Final read-only verification

On December 24, 2026, approximately 10:21–10:23 a.m. Mountain (17:21–17:23 UTC), Codex independently re-audited the live state. This closeout records the readback only; it did not require new domain, Hyper-V or Proxmox changes. The prior date-stamped [production receipt report](evidence/q031-plus-20261223/srv-3-production.txt) identifies the test-server host and timestamp; the [client report](evidence/q031-plus-20261223/ws-4-production.txt) is from the test workstation. These are observations of test endpoints, not production computers.

- DC01: exactly ten custom production policy links: account policy at domain root order 1; server AuditPlus, Audit and Firewall at server OU orders 1–3; workstation AuditPlus, Audit, Firewall, SessionSecurity, LocalAdministrators and Tier0LogonDeny at workstation OU orders 1–6. The default domain root policy remains linked at order 2, and the default DC policy remains at order 1 of the DC OU. The two default policies' protected configuration was unchanged on DC01; password and lockout values stayed unchanged.
- The original and expanded audit settings matched the intended DC01 configuration. The base server and workstation policies each retain 18 subcategories; the workstation AuditPlus has 20 and the server AuditPlus has 21. Settings remained unchanged during this closeout. Other original required audit subcategories are not all enabled; the evidence does not establish preserving every production computer's custom pre-existing audit configuration.
- The USB policy was compared against the retained XML with normalized representation: observation ReadTime, help-string newline representation, GUID letter casing and declared encoding were normalized, and the complete remaining XML compared equal. USB remains unlinked; this is settings verification, not actual device rejection.
- The current test-state/cleanup readback matched the expected off/disconnected test arrangements, the client returned to the Workstations OU, and the temporary harness was unlinked/disabled. The [final link record](evidence/q031-plus-20261223/final-state-production.txt) retained both test VMs off. Neither VM was turned on during closeout. Existing protective rules are not treated as temporary leftovers.
- The historical December 24 summary says all 14 GPO SYSVOL files, computer versions and links matched DC02. The independent remote query returned 0x80072020 and no retained raw 14-policy record was available; therefore the broad replica assertion is historical and NOT independently proven. The error does not prove actual replication failure. No claim of current full two-DC equality is made.
- The original server rollback full-list claim cannot independently be reproduced from the retained first-era start report: [srv-0-baseline](evidence/q031-staged-20261223/srv-0-baseline.txt) lists nine subcategories while [srv-5-rollback-full-audit](evidence/q031-staged-20261223/srv-5-rollback-full-audit.txt) lists the full post-state. The original workstation lacked a full initial capture; uncaptured subcategories were restored to Windows defaults. The later full staged AuditPlus server [before](evidence/q031-plus-20261223/srv-0-before.txt) and [rollback](evidence/q031-plus-20261223/srv-2-rollback.txt) compare exactly. This narrower test does not retroactively prove the earlier full state, nor a separate untouched control.
- The Phase 8 and Phase 9 notice screenshots are byte-identical. The latter cannot independently prove the separate Phase 9 observation; the retained text is the evidence. Both test-machine HTML results are retained; no actual production receipt was checked.

This closes the documentation and decision gate only. There is no live security-change authorization here.

## Follow-up test batch - December 24, 2026

After closeout I approved a [test-computer-only batch](evidence/q031-batch-20261224/record.md). It proved full-category auditing on both test computers, client inbound blocking, removal of a named unauthorized administrator, an exact rollback of the batch's changes with a server control, and DC02 policy file and link equality (this replaces the DC02 limitation above). It found that the client writes no firewall drop log. The phase dispositions do not change: nothing new is linked in production and the other items stay deferred.

**Added later the same day:** I approved linking `P05-WS-FirewallLogFolder` to the Workstations OU to fix the missing drop log, so there are now eleven custom links. A rollback must include it. The test client received it; no real production computer was checked.

**Real computer, later the same day:** a physical Windows 11 PC [received all eight workstation-applicable policies](evidence/q031-real-pc-20261224/record.md). This replaces "no real production computer was checked" above. Effective values and a real member server remain unchecked.

**Screen lock, later the same day:** the real PC [locked after being left idle](evidence/q031-real-pc-20261224/record.md#screen-lock-phase-6-one-part), with the 600-second value in place. Phase 6 was still waiting on administrator removal and the USB block at that point.

**USB block, later the same day:** a real stick was [refused on the real PC](evidence/q031-real-pc-20261224/record.md#usb-block-phase-6-one-part) with the policy filtered to that PC only. It is unlinked again. Phase 6 was still waiting on administrator removal at that point.

**Administrator removal, later the same day:** a planted test account was [removed on the real PC](evidence/q031-real-pc-20261224/record.md#administrator-removal-phase-6-one-part) and the other four members stayed. The test policy is unlinked again.

**Refused sign-in, later the same day:** a throwaway member of the high-privilege group was [refused at the real PC](evidence/q031-real-pc-20261224/record.md#refused-high-privilege-sign-in-phase-7-local-part). Remote Desktop was still to be tested at that point.

**Refused Remote Desktop sign-in, later the same day:** the same throwaway account was [refused over Remote Desktop](evidence/q031-real-pc-20261224/record.md#refused-remote-desktop-sign-in-phase-7-remote-part) although it was in the PC's Remote Desktop Users group.

**Remote Desktop restriction, later the same day:** `P05-WS-RdpSource` was [linked for the one real PC and tested](evidence/q031-real-pc-20261224/record.md#remote-desktop-source-restriction-phase-5-one-part) with a refused and an allowed source. A rollback must include it.

## Rollback and revival

I retained the historical eight-link procedure for the first deployment and the separate two-link AuditPlus procedure. They together account for ten custom active links. If a new change window later requires rollback, first capture exact current links/order, GPO settings, target membership and complete effective audit/user-right/firewall/registry baseline per approved endpoint; use backups and a verified recovery path. Explicitly identify all ten custom links (or the intended subset) and preserve the two default policies and their intended links/order. Unlink only the approved custom policy scope, not the default GPOs. Audit settings, security group membership and user rights can persist after unlinking; restore exact captured differences per target rather than applying generic Windows defaults or blindly removing a pre-existing group. Verify allowed and denied behavior, RSoP and effective settings and retain before, applied and restored evidence. The USB policy has no active link to remove. This is a rollback planning boundary, not an executed recovery or permission to perform one.

## Closeout checklist

- [x] Every phase is Complete or explicitly Deferred with a named trigger; the original untested requirements are not labeled passed.
- [x] Dated phase table, matching first-person phase narratives, collaboration account, reproduction boundary and sequential handoff are in [README.md](README.md).
- [x] Evidence retained and linked. Existing safe proof images are reused; no image is counted as independent proof of a different event when the bytes are identical. Audit/backup/final configuration and document-only work use text evidence or private backup summaries rather than screenshots of sensitive content.
- [x] The final read-only verification and all known limits are documented; no new live commands or repair were required during closeout.
- [x] Owner acceptance recorded; current open technical limits carried forward below, not deleted.
- [x] Public evidence review separates credentials from internal topology metadata. Existing reviewed material includes internal names, addresses, usernames and security identifiers (SIDs); this accepted portfolio retains them and is not an anonymized security report. No new credential or private material is added.
- [x] Owner README and [projects index](../README.md) and [repository index](../../README.md) reconciled to the accepted scope.
- [ ] Downstream canonical family tracker, referenced repo navigation and vault updates are separate coordinated publication steps. Actual completion is verified by their own merged heads/readbacks; this owner file does not assert unpublished results.
- [x] STAR summary and five-part collaboration record included; Q032 remains an unauthorized planned successor.

## Carried-forward decisions

| Item | Owner and location |
|---|---|
| Remaining original Phase 9 tests and prerequisites | Leonel; scope and triggers in this closeout, not an active task |
| Windows 11 qualification / temporary test guest recovery history | Leonel and future authorized Windows-client operator; preserved local historical records, no change to the old VM |
| Replica DC02 comparison limitation | Closed December 24 by the saved DC02 check |
| Actual production endpoint receipt, baseline preservation and rollback | Leonel; future endpoint-specific validation under Phase 8–10 triggers |
| Existing privacy exposure | Leonel; review internal identifiers if choosing an anonymized future publication, no secret values included here |

## STAR summary

**Situation:** I had a live directory with only default domain policies and a need for staged security baselines.
**Task:** I wanted independent verification of custom GPOs, policy behavior and recovery.
**Action:** I staged and corrected custom policies, fixed audit coverage and a domain reachability issue, applied the authorized links, preserved test evidence and requested a re-audit.
**Result:** The accepted ten-link baseline is documented and verified on DC01, with test receipt and defined deferrals. I accepted the reduced scope on December 24, rather than representing unperformed tests as complete.

## How We Worked Together

### My Input And How I Helped

I approved the scoped changes and production links, directed the December 23 test window without new backups, reviewed the independent re-audit and expressly accepted the reduced scope at 10:26 a.m. Mountain on December 24. I retained all unproven work as deferred.

### What Codex Did And How

Codex planned, reviewed and independently compared the evidence with the original phase requirements. It identified the missing tests and later performed the read-only DC01 and test-state re-audit, including XML comparison and the replica evidence limitation.

### What Claude Did And How

Claude Code conducted the staged implementation and test windows, fixed the initial audit design and approved route/DNS issue, gathered the configuration and behavior evidence and published the historical technical reports.

### How We Communicated And Completed The Project

I issued approvals and the final acceptance in chat. The agents recorded test results and later corrections in the linked evidence. The final documentation links that record, states the limits and preserves the original phase requirements.

### Pushback And How We Resolved It

The prior status of Complete was challenged because the original scope was narrowed. The audit exposed the missing negative tests, incomplete original rollback, production receipt gap and other differences. I elected to accept the reduced scope and close with those explicit deferred triggers.

## What Happens Next

I closed Q031 with accepted deferrals. Q032 - File Server, NTFS, and Access Governance remains planned and unstarted in the [authoritative queue](https://github.com/vushueh/family-projects-ai-playbook/blob/main/docs/homelab-goals.yaml). The handoff does not start or authorize that work.
