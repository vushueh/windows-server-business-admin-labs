# Phase 4: member server audit list

**In short:** six extra things a server could record. Four were seen working on the test server. None is linked in production. I accepted Phase 4 with those gaps.

**Status:** tested on the test server December 24, 2026, then removed. Not linked in production.

Scope: an ordinary member server with no file, web or database role. "Today" is from the [test server capture](evidence/q031-batch-20261224/srv-0-control-before.txt).

## The six additions (as planned before the test)

| Subcategory | Today | Proposed | What it records | Test |
| --- | --- | --- | --- | --- |
| Security System Extension | Off | Success and Failure | A service or driver component being added | Create a test service |
| Other Object Access Events | Off | Success and Failure | Scheduled tasks created or changed | Create a test task |
| MPSSVC Rule-Level Policy Change | Off | Success and Failure | Firewall rules changing | Add a test rule |
| Authorization Policy Change | Off | Success | User rights being granted or removed | Grant a right to a test account |
| Other Logon/Logoff Events | Off | Success and Failure | Remote sessions reconnecting, screen lock and unlock | Disconnect and reconnect |
| Plug and Play Events | Off | Success | A new device appearing | Attach a virtual disk |

Everything on today stays on.

## Left off on purpose

| Subcategory | Why |
| --- | --- |
| Filtering Platform Connection and Packet Drop | Very high volume; the firewall log already records drops |
| Detailed File Share, File System, Registry | Noisy, and the last two need per-folder rules that are not defined |
| Handle Manipulation, Token Right Adjusted, Process Termination, Non Sensitive Privilege Use | Mostly noise on a small server |

Not proposed: recording command lines with process creation, because command lines can contain passwords.

## Test and undo

1. Link a new policy to the server test OU only.
2. Capture the audit settings before and after.
3. Run each test above and find its event. Include one failed sign-in.
4. Unlink and confirm the settings match the "before" capture.

Production linking is a separate decision.

## Results

I approved testing this list. `P05-Test-SrvAudit` was linked only to the server test OU ([output](evidence/q031-p4-20261224/test-output.txt)). Each action was run before and after linking.

| Subcategory | Setting applied | Event without the policy | Event with it |
| --- | --- | --- | --- |
| Security System Extension | Yes | None | 4697 |
| Other Object Access Events | Yes | None | 4698 |
| MPSSVC Rule-Level Policy Change | Yes | None | 4946 |
| Authorization Policy Change | Yes | None | 4704 |
| Plug and Play Events | Yes | None | **None**: attaching a virtual disk logged no 6416 |
| Other Logon/Logoff Events | Yes | Not tested | Not tested: needs a signed-in desktop session |

After unlinking, all 59 subcategory settings matched the "before" capture ([before](evidence/q031-p4-20261224/audit-before.txt), [applied](evidence/q031-p4-20261224/audit-applied.txt), [after](evidence/q031-p4-20261224/audit-after.txt)). A failed password sign-in was not tested. The test server is off again.
