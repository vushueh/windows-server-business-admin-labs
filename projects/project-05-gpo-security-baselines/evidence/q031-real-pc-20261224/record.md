# Receipt on a real computer: December 24, 2026

I restarted a physical Windows 11 domain PC twice over remote control and ran `gpresult` as administrator. It received all eight Project 05 policies that apply to a workstation ([output](gpresult-computer.txt)). The sign-in notice from `P05-WS-SessionSecurity` appeared:

<img src="../screenshots/p05-phase10-real-pc-logon-notice.png" alt="Authorized Use Only sign-in notice on the real PC" width="900">

<img src="../screenshots/p05-phase10-real-pc-firewall-log-true.png" alt="Result line reading firewall log: True" width="900">

The firewall log existed. It was not checked before the fix, so this does not show that the fix created it.

Not shown: the effective value of each setting, a before-and-after comparison on this PC, or receipt on a real member server.
