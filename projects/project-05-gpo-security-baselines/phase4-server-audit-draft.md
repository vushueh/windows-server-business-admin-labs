# Phase 4: member server audit list (draft)

**Status:** draft awaiting my approval (December 24, 2026). Nothing has been changed.

Scope: an ordinary member server with no file, web or database role. "Today" is from the [test server capture](evidence/q031-batch-20261224/srv-0-control-before.txt).

## Proposed additions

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
