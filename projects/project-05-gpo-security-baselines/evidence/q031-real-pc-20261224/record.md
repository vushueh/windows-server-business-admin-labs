# Receipt on a real computer: December 24, 2026

I restarted a physical Windows 11 domain PC twice over remote control and ran `gpresult` as administrator. It received all eight Project 05 policies that apply to a workstation ([output](gpresult-computer.txt)). The sign-in notice from `P05-WS-SessionSecurity` appeared:

<img src="../screenshots/p05-phase10-real-pc-logon-notice.png" alt="Authorized Use Only sign-in notice on the real PC" width="900">

<img src="../screenshots/p05-phase10-real-pc-firewall-log-true.png" alt="Result line reading firewall log: True" width="900">

The firewall log existed. It was not checked before the fix, so this does not show that the fix created it.

Not shown: the effective value of each setting, a before-and-after comparison on this PC, or receipt on a real member server.

## Screen lock (Phase 6, one part)

I disconnected the remote session, with "lock after session end" unticked, and left the PC alone. It showed the lock screen. `InactivityTimeoutSecs` read `600` on the PC. I did not time the moment it locked.

<img src="../screenshots/p05-phase6-real-pc-lock-screen.png" alt="Lock screen showing 6:19, Thursday December 24" width="900">

## USB block (Phase 6, one part)

I linked `P05-WS-UsbBlock` to the Workstations OU, filtered so only this PC could apply it, ran `gpupdate /force`, restarted and plugged in a real USB stick. Opening it was refused. I then unlinked the policy and restored its original filter. After a policy update and restart, the stick opened again (my observation, no screenshot).

<img src="../screenshots/p05-phase6-real-pc-usb-gpupdate.png" alt="Policy update completed" width="900">

<img src="../screenshots/p05-phase6-real-pc-usb-denied.png" alt="D drive is not accessible, access is denied" width="702">

Not checked: an audit event for the block, a phone or camera, and writing to the stick.

## Administrator removal (Phase 6, one part)

I added the disabled test account `q031-learner` to the PC's local Administrators. In Group Policy Management I filtered `P05-Test-AdminCleanup` to this PC only and linked it to Workstations.

<img src="../screenshots/p05-phase6-real-pc-admin-added.png" alt="Test account added to local Administrators" width="900">

<img src="../screenshots/p05-phase6-real-pc-admin-cleanup-choose-pc.png" alt="Choosing the one computer" width="900">

<img src="../screenshots/p05-phase6-real-pc-admin-cleanup-filtered.png" alt="Filtered to one computer" width="900">

<img src="../screenshots/p05-phase6-real-pc-admin-cleanup-select-gpo.png" alt="Selecting the policy to link" width="900">

<img src="../screenshots/p05-phase6-real-pc-admin-cleanup-linked.png" alt="Test policy linked to Workstations and filtered to one PC" width="900">

After `gpupdate /force` the test account was gone and the four other members remained (`Administrator`, `Chongong`, `Domain Admins`, `GG-WorkstationAdmins`).

<img src="../screenshots/p05-phase6-real-pc-admin-removed.png" alt="Administrators list before and after the policy update" width="900">

I then deleted the link and restored the filter to Authenticated Users. A read-only check from DC01 confirmed no link, the original filter and the test account still disabled.

<img src="../screenshots/p05-phase6-real-pc-admin-cleanup-unlinked.png" alt="No links and Authenticated Users in security filtering" width="900">

This removes one named account only. It does not remove unknown accounts.

## Refused high-privilege sign-in (Phase 7, local part)

I created the throwaway account `t0-test`, added it to `GG-Tier0-Admins` (which belongs to no other group) and tried to sign in with it on the real PC through Switch user. A read-only check confirmed the group membership.

<img src="../screenshots/p05-phase7-real-pc-t0-test-create.png" alt="Creating t0-test" width="440">

<img src="../screenshots/p05-phase7-real-pc-t0-test-group.png" alt="Adding t0-test to the group" width="900">

The sign-in was refused:

<img src="../screenshots/p05-phase7-real-pc-tier0-refused.png" alt="The sign-in method you're trying to use isn't allowed" width="900">

No real administrator account was used. The Remote Desktop test follows.

## Refused Remote Desktop sign-in (Phase 7, remote part)

Remote Desktop was already on for the real PC (and stays on). I added `t0-test` to its local Remote Desktop Users group so the account would otherwise be allowed, and connected from another computer. The sign-in was refused:

<img src="../screenshots/p05-phase7-real-pc-rdp-refused.png" alt="Remote Desktop sign-in refused for lack of the right" width="900">

The group listing showed `CHONGONG\t0-test` before the cleanup and no members after it. My own account still worked on the PC. The test account was disabled later the same day (read-only check).

## Remote Desktop source restriction (Phase 5, one part)

`P05-WS-RdpSource` blocks TCP and UDP 3389 from every address except my management computers. A block rule was needed because the PC's local Remote Desktop rule allows any source. It is linked to Workstations and filtered to this PC only, and it stays.

| Allowed | What it is |
| --- | --- |
| `192.168.10.25` | Admin PC on the home network |
| `192.168.10.244` | MacBook on the home network |
| `192.168.10.235`, `192.168.20.11` | Domain controller |
| `192.168.10.35` | Proxmox, which carries Tailscale connections to this network |

| TCP 3389 test | Domain controller | Admin PC |
| --- | --- | --- |
| Before the policy | Reached | Reached |
| Policy without the domain controller | Refused | Reached |
| Domain controller's real address added | Reached | Reached |

Limits: allowing `192.168.10.35` admits any Tailscale device using that route. These are network address rules, and home addresses can change unless reserved. I later connected from the MacBook successfully (my report, no screenshot). UDP was not probed, and removing the policy as a rollback was not exercised.
