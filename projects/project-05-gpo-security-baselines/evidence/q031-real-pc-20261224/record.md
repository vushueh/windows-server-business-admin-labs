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

I linked `P05-WS-UsbBlock` to the Workstations OU, filtered so only this PC could apply it, ran `gpupdate /force`, restarted and plugged in a real USB stick. Opening it was refused. I then unlinked the policy and restored its original filter.

<img src="../screenshots/p05-phase6-real-pc-usb-denied.png" alt="D drive is not accessible, access is denied" width="702">

Not checked: an audit event for the block, a phone or camera, and writing to the stick.
