# Q031 staged test: December 23, 2026 (Mountain; December 24 UTC)

Executor: Claude Code, with a Codex read-only review of the authoring script. Approval: Leonel, in chat: no backups, run the project's tests and complete it today. No VM backup or checkpoint was taken for this run.

## Targets

| Role | Computer | Test OU |
| --- | --- | --- |
| Server | `Q031-SRV-TEST`, Windows Server 2022 evaluation, newest hotfix March 2022; joined offline with `djoin` | `OU=P05-Staging,OU=Servers,OU=ManagedComputers` |
| Client | `DESKTOP-PGMHP9F` (`WIN10-CLIENT`), Windows 10 evaluation. Replaces the planned Windows 11 VM131, which has no usable administrator session | `OU=P05-Staging,OU=Workstations,OU=ManagedComputers` |

The client was observed through a temporary startup-script policy that captured state and shut the client down ([capture script](../../scripts/Get-P05EffectiveState.ps1)). Policies were authored unlinked with [New-P05StagedPolicies.ps1](../../scripts/New-P05StagedPolicies.ps1).

## Results

| Check | Before | Applied | After rollback | Evidence |
| --- | --- | --- | --- | --- |
| Server gpresult | Default Domain Policy | adds P05-SRV-Audit, P05-SRV-Firewall | Default Domain Policy | [before](srv-0-baseline.txt), [applied](srv-3-applied-v2.txt), [rollback](srv-4-rollback-v2.txt) |
| Server process-creation events (4688) | 0 | 2 | 0 | same |
| Server dropped-packet logging, probe to port 4444 | no log file | probe logged | no new entries in the first run | [log](srv-1-firewall-log.txt) |
| Server full audit list | captured | baseline categories kept | matches original exactly | [full list](srv-5-rollback-full-audit.txt) |
| Client gpresult | Default Domain Policy | five P05-WS policies | Default Domain Policy | [before](ws-0-baseline.txt), [applied](ws-2-applied.txt), [rollback](ws-3-rollback.txt) |
| Client process-creation events | 0 | 2 | 0 | same |
| Client lock limit, notice, firewall logging | unset / off | 600 s, notice, on | unset / off | same |
| Client Administrators | 3 members | adds `GG-WorkstationAdmins` | 3 members | same |
| Client deny-logon rights | Guest | adds `GG-Tier0-Admins` | Guest | same |

Sign-in notice on screen while applied:

<img src="../screenshots/p05-phase8-client-logon-notice-applied.png" alt="Logon notice shown on the test client" width="900">

Sign-in screen after rollback, no notice:

<img src="../screenshots/p05-phase8-client-signin-after-rollback.png" alt="Sign-in screen without the notice after rollback" width="900">

## Production links (Phase 9)

Leonel approved the links in chat after the affected computers were listed. Eight policies were linked ([link output](production-links.txt); two auditing links were [added later](../q031-plus-20261223/record.md)):

- `P05-WS-*` (five) on `OU=Workstations,OU=ManagedComputers`
- `P05-SRV-Audit`, `P05-SRV-Firewall` on `OU=Servers,OU=ManagedComputers`
- `P05-Domain-AccountPolicy` at the domain root, link order 1, user settings disabled

Domain password and lockout values read identically before and after. The PDC's gpresult shows the account policy applied. The test client, placed back in its test child OU so that only it ran the capture script, received all five workstation policies and the account policy through the production links ([report](ws-4-production-links.txt)).

<img src="../screenshots/p05-phase9-client-logon-notice-production.png" alt="Logon notice on the test client through the production links" width="900">

No other workstation was checked for receipt. Server policy delivery through the production link was not observed, because the test server was already off. Policy settings as linked are exported in [gpo-reports](gpo-reports/).

## Defect found and fixed

The first audit design listed only the new settings. Once applied, every unlisted subcategory became "No Auditing" ([first client run](ws-1-applied-first-audit-design.txt)), including Network Policy Server, and unlinking did not restore them. Both audit policies now carry the default set plus the additions, and the server's original audit list was restored and compared line by line.

## Rollback notes

Unlinking alone does not undo audit settings, group membership or user rights. Those were reverted explicitly. On the client, subcategories outside the nine captured before the first run were restored to Windows defaults, not to a captured value.

## Not tested

- The 600-second lock actually locking, and a Tier 0 logon being refused. Both need a sign-in; only the effective settings were verified.
- A blocked-port probe on the client (no firewall log entry was captured there).
- Windows 11 behavior.
- Receipt on any production computer.
- An HTML gpresult report; gpresult evidence is text.

## End state ([after staged tests](cleanup.txt), [after production linking](final-state.txt))

The eight production links above are in place. Both default policies are unchanged. The client is back in `OU=Workstations` with its original DNS (192.168.20.11, 8.8.8.8), is Off, and holds the workstation settings from its last refresh. The server is Off, disconnected, still domain-joined in its test OU (which inherits the Servers links), with the run's added NIC rules removed. The temporary collector policy is unlinked, disabled and its script files removed.

## Rolling back production

1. Remove the eight links with `Remove-GPLink` (the policies stay).
2. On each computer that applied them: restore the audit settings, remove `GG-WorkstationAdmins` from local Administrators, and reset the two deny-logon rights. Unlinking does none of this.
3. Confirm with `gpresult /r /scope computer` and `auditpol /get /category:*`.

## Finding followed up

From VLAN 40, 192.168.20.11 did not answer while 192.168.20.12 did. The client listed .11 as its first DNS server, so it could not find the domain until DNS was pointed at .12. The cause was a stale static route on DC01, fixed and verified later the same day; a DNS record gap found afterwards was also fixed. See the [diagnosis note](../../../../docs/dc01-vlan40-route-diagnosis-20261223.md). That check also showed `Q031-SRV-TEST` receiving the server policies and the account policy through the production links.

## Accepted closeout - December 24, 2026

The owner accepted the documented reduced scope at 10:26 a.m. Mountain; see the [controlling closeout](../../project-closeout.md). The eight-link results above are historical. Two later AuditPlus links make ten current custom links; use the [combined current rollback boundary](../../project-closeout.md#rollback-and-revival) rather than treating the original eight-link procedure as the whole deployment. The later staged Plus server before and rollback reports match exactly, but the first-era server baseline lists nine audit subcategories, not a full baseline, and its asserted exact full original comparison cannot independently be repeated from retained evidence. The known incomplete original client baseline and no untouched control remain deferred, as do the original negative tests and production receipt. The final-state snapshot above is historical; the [later final state](../q031-plus-20261223/final-state-production.txt) and final read-only re-audit supersede it. The earlier absence of HTML gpresult is also historical; both test-machine HTML reports now exist, but production endpoint receipt is not verified.
