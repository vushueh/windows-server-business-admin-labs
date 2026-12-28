# Project 06: the steps that need my approval

**Status:** prepared, not run. Each step is its own decision. Do them in order, one at a time, and stop if a check fails.

Every script here only prints a plan until `-Apply` is added.

| Step | What changes | Where | Undo |
|---|---|---|---|
| A | I choose the administrator password | WIN-FS01 console | Not needed |
| B | WIN-FS01 gets a network card, then Windows updates and activation | Hyper-V, WIN-FS01 | Remove the network card |
| C | One new group, one new group membership | The domain | Take GG-IT-Admins back out; leave the empty group |
| D | WIN-FS01 joins the domain | The domain, WIN-FS01 | Leave the domain; disable the computer account and move it to Quarantine. Only until Project 07 starts, because later projects depend on it |
| E | Department access and shares go on | WIN-FS01 | Run `Set-P06FileServer.ps1` without the groups after removing the shares |
| F | File changes are recorded | One new policy, WIN-FS01 only | Unlink the policy |
| G | Old files are copied | WIN-FS01 | Delete the copies; the originals never change |

## A. First sign-in

1. On the Hyper-V server, open **Hyper-V Manager**.
2. Right-click **WIN-FS01** and choose **Start**, then **Connect**.
3. Answer the Windows questions and choose the administrator password. Save it in the password manager. It is never written in a script or in this repository.

Check: Server Manager opens, and `D:\Shares` holds seven folders. Then copy the [shared-server](../../../shared-server/) folder to `C:\Projects\Shared`, run `Test-SharedServer.ps1` there as administrator, and keep the result. The licence line fails until step B is done, and the shadow copy line until the first copy at 7 AM or noon.

## B. Network, updates and activation

The installer is from March 2022, so the server must be updated before it joins the domain. The evaluation lasts 180 days and has to reach Microsoft to activate.

Decide first: which network, and which fixed address. Servers use VLAN 20, but the last test server used VLAN 40 to stay away from the domain controllers while it was out of date. Use VLAN 40 for updates, then move it.

```powershell
Add-VMNetworkAdapter -VMName WIN-FS01 -SwitchName 'vSwitch-LAN'
Set-VMNetworkAdapterVlan -VMName WIN-FS01 -Access -VlanId 40
```

Check: Windows Update finds nothing more, and `slmgr /xpr` shows an end date. **Write that date down.** This server stays, so it needs a permanent licence before then; see [Before More Is Added](../../../shared-server/README.md#before-more-is-added).

## C. Groups

Run on a computer with the Active Directory tools, first without `-Apply`.

```powershell
.\Set-P06DomainGroups.ps1
```

The plan should show two changes only: create `DL-Finance-Share-RO`, and add `GG-IT-Admins` to `DL-IT-Share-Full`. The plan reads the domain, so the result can differ if somebody has already made these changes.

## D. Join the domain

Before: a fresh system-state backup of the domain controller, and a Hyper-V checkpoint of WIN-FS01. Delete the checkpoint the same evening, once the check below passes. Never go back to it later.

```powershell
Add-Computer -DomainName Chongong.local -OUPath 'OU=Servers,OU=ManagedComputers,DC=Chongong,DC=local' -Restart
```

Windows asks for the domain account. Type it there, never in the command.

Check: `gpresult /r /scope computer` lists the three server policies from Project 05. **Save this output.** It is the real member server that [Project 05 Phase 9](../../project-05-gpo-security-baselines/project-closeout.md) is waiting for.

## E. Department access

On WIN-FS01, in `C:\Q032`:

```powershell
.\Set-P06FileServer.ps1 -Stage Full
.\Set-P06FileServer.ps1 -Stage Full -Apply
```

If any group is missing, it stops before changing anything. When the department shares work, change `P06 step E` to `active` in the [server map](../../../shared-server/server-map.json).

Check from a normal PC: a Finance person opens `\\WIN-FS01\Finance` and is refused at `\\WIN-FS01\HR`. Then run `Get-P06AccessReview.ps1` and read who has access.

Two checks could not be done before the first sign-in, so do them here:

1. **The daily copy runs by itself.** After 7 AM or noon, run `vssadmin list shadows`. A new copy of D: should be listed.
2. **A person restores their own file.** As a Finance person, delete a test file that existed at the last copy. Right-click the Finance folder, choose **Properties**, then **Previous Versions**. Choose **Open**, not Restore, and copy only that file back. Restore would put back the whole folder and overwrite newer files. If the list is empty, stop and treat it as a fault.

## F. Record file changes

```powershell
.\New-P06AuditPolicy.ps1 -Step Create -Apply
```

Make the one setting it prints, then use the id it printed:

```powershell
.\New-P06AuditPolicy.ps1 -Step Link -Id <id> -Apply
```

It refuses to link if any other computer could receive the policy. The two default domain policies are not touched.

Check: delete a test file as a normal person, then find event 4663 on WIN-FS01.

## G. Copy the old files

First list what is really shared today. This only reads:

```powershell
Get-SmbShare | Where-Object Special -eq $false
```

Then one folder at a time, first without `-Apply`:

```powershell
.\Copy-P06Share.ps1 -From '\\WIN-PRQD8TJG04M\<share>' -To Finance
```

It never overwrites a file and never changes the original. It compares every file afterwards. Keep the old shares until people have used the new ones for two weeks.
