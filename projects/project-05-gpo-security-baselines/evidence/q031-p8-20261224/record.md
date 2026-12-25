# Phase 8: remove the policies and put them back (December 24, 2026)

On the two test machines only, I blocked policy inheritance on their `P05-Staging` OUs, captured the settings, restored inheritance and captured again. No production link changed.

| Comparison | Client (Windows 10) | Server (Windows Server 2022) |
| --- | --- | --- |
| With vs without | Settings dropped back ([with](ws-with.txt), [without](ws-without2.txt)) | Settings dropped back ([with](srv-with.txt), [without](srv-without.txt)) |
| With vs restored | Identical ([restored](ws-restored2.txt)) | Identical ([restored](srv-restored.txt)) |
| Untouched control | | Server unchanged while the client was tested ([control](srv-control.txt)) |

## What went away with the policies

Audit settings, firewall drop logging, the screen lock value, the sign-in notice, the high-privilege sign-in block, and the password and lockout rules for local accounts (minimum length went from 14 to 0).

## What stayed behind

- `GG-WorkstationAdmins` remained in the client's local Administrators.
- The firewall log folder remained.

Anyone rolling back must remove these by hand if they are unwanted.

## Limits

- The "without" state is the computer with no inherited domain policy, which also removes the Default Domain Policy. It is not the state from before this project.
- The client runs Windows 10, not Windows 11.
- The one-PC Remote Desktop and USB policies were not part of this test.
- The applied-policy names are left out of these captures: my filter also matched policies listed as not applied. The setting values are the evidence.
