# Closeout audit and follow-up: December 23, 2026 (lab-clock date)

A second review of the published work found that some original requirements were narrowed without being listed as exceptions. It was right. This records the gaps and what was done next.

## Original requirements not met

The October design proposed some of these reductions, but they were not accepted as exceptions. That design file is kept locally, not published.

| Phase | Originally required | Delivered | State |
| --- | --- | --- | --- |
| 3 | 15-minute lockout | 30 minutes, the domain's existing value | Kept on purpose; 15 would be weaker |
| 4 | Success and failure for all audit categories | Windows default categories plus selected additions, later including sensitive privilege use, removable storage and file share (servers); other categories not audited | Open |
| 5 | Allow Remote Desktop from management (Tailscale) only | Inbound block with local rules merged; no source restriction | Open |
| 6 | Remove unauthorized local administrators; disable USB | Administrator group only added; removable-storage block built but not linked | Open |
| 7 | Tier 0 accounts refused at sign-in | Deny right effective; no refused sign-in observed | Open |
| 8 | Proven rollback | Client subcategories outside the nine captured first were restored to Windows defaults, not a captured state; no untouched control computer | Cannot be proved from the captured data |
| 9 | Policies received in production | Links verified; no production computer's receipt verified | Open |
| 10 | gpresult proof | Text for both test computers and the PDC; HTML for both test computers; none from production | Partly closed |

## Also not tested

- Firewall blocking on the client
- Behavior on Windows 11; the test client is Windows 10
- Actual rejection of a USB drive or phone, and a removable-storage audit event
- The inactivity lock engaging after ten minutes

## Later the same day

A USB block and extra audit categories were [built and tested on the two test computers](../q031-plus-20261223/record.md). The two auditing policies are now linked in production and were received by both test computers. Phase 4 still does not cover every original audit category. The USB block is not linked, so that Phase 6 gap remains.

## Closed in this follow-up

| Item | Result |
| --- | --- |
| Replica DC | Rechecked December 24: all 14 policies' SYSVOL files identical, computer versions equal and policy links matching on DC02 |
| Phase 2 backup payloads | Both sets of default-policy backups match the live SYSVOL files byte for byte. The catalog shows a November 1 system-state backup. No restore was performed |
| HTML gpresult | [Server report](srv-6-gpresult.html), showing the winning policy for each setting |
| Leftovers | Two expired October scheduled tasks exported and removed; the disabled test policy's startup entry cleared; temporary folder removed |

<img src="../screenshots/p05-phase10-server-gpresult-html.png" alt="HTML Group Policy result from the test server" width="900">

## Other notes

- The Phase 9 sign-in notice screenshot is identical to the Phase 8 one, so it is not independent proof. The [Phase 9 text report](ws-4-production-links.txt) is.
- Of the production workstations, only `DESKTOP-QVM6OQN` has authenticated to DC01 recently, shortly before the links were made.

## Owner acceptance - December 24, 2026

I accepted the reduced scope at 10:26 a.m. Mountain (17:26 UTC) after the independent 10:21–10:23 read-only re-audit. This is the historical audit of the gaps, not an active blocker register. The [accepted closeout](../../project-closeout.md) supplies the final phase dispositions, precise revival triggers and combined rollback boundary. All original unmet or untested Phase 4–10 requirements remain deferred, not passed. The first-era server full rollback is not independently proven because the retained original baseline has only nine audit categories; the later staged Plus server before/rollback full output matches exactly. The historical broad 14-policy DC02 comparison above was reported, but was not independently reproduced: remote readback returned 0x80072020 and no raw matching record was available. That error does not prove replication failure. The final DC01 state, ten links, 18-category original policies and expanded 20/21 categories, normalized full USB XML equality, unchanged defaults and clean test state are in the closeout. No actual production computer receipt was tested; the older 'Open' entries above are now accepted deferred items. No new live changes were made for this acceptance.
