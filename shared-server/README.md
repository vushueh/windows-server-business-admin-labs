# One Shared Windows Server

I do not want a new Windows Server for every project. WIN-FS01, built in Project 06, is the one member server that later projects build on. Each project adds its own part, and everything before it must keep working.

This page is the rule book. It was written on December 28, 2026 by Claude Code after I asked for it, with a separate read-only review of all the plans by Astra 6.3. It changes plans only. Nothing in it is installed yet, and every live step still needs my yes.

## How Every Project Runs

| Part | Who | What happens |
|---|---|---|
| 1. Prepare | Claude | Builds and tests everything that can be done safely without me, first on a throwaway copy. Stops before anything that needs my password, my decision or my approval. |
| 2. Practise | Me, with Claude guiding | I do the real job by hand, one step at a time: sign in, set it up, check it, then solve a realistic problem. |
| 3. Check the others | Claude | Runs the [server check](#the-check-that-protects-earlier-projects) so the new project has not broken an older one. |
| 4. Write it down | Claude | Updates the project page and the [server map](server-map.json), with screenshots. |

A project is finished only when I have done part 2 myself.

## Where Each Project Goes

| Project | On WIN-FS01 | Somewhere else, and why | My practical case |
|---|---|---|---|
| [P06](../projects/project-06-file-server-access-governance/) / Q032 | Department folders, limits, daily copies | Groups and policies live on the domain controllers | A person deleted a file and wants it back. HR asks who can open its folder. |
| [P07](../projects/project-07-windows-client-lifecycle/) / Q033 | Nothing new; it serves the mapped drives | WIN-WS01 is a Windows 11 PC, not a server | A new person starts on Monday, and another one leaves on Friday. |
| [P08](../projects/project-08-hyperv-operations/) / Q034 | Nothing new | The virtual machines live on the Hyper-V host. Risky practice runs on the throwaway copy. | An update breaks a machine and I roll it back. |
| [P09](../projects/project-09-powershell-admin-platform/) / Q035 | Windows Admin Center, scripts, reports | Jobs that must run on a domain controller or the Hyper-V host stay there | Monday's report shows an account nobody has used for months. |
| [P10](../projects/project-10-security-monitoring-ir/) / Q036 | Collects the security events | Sysmon is tried on WIN-WS01 first | Somebody is locked out, and I find which computer caused it. |
| [P11](../projects/project-11-backup-disaster-recovery/) / Q037 | Its own backup | Each domain controller backs up itself. Restores are practised on isolated copies. | A folder is lost, then a whole machine is lost. |
| Q038 LAPS and gMSA | One report task runs with a managed account | The changing administrator password is tried on WIN-WS01 first | I fetch today's administrator password the right way, and see that yesterday's no longer works. |
| Q039 JEA and ASR | A limited admin entry point | Attack blocking is tried on WIN-WS01 in watch-only mode first | A helper may restart one service, and nothing else. |
| Q040 RDS and IIS off the DC | Nothing | Practised on the throwaway copy, then the old roles leave the domain controller | I move a service, test it, and go back when it fails. |
| [P12](../projects/project-12-m365-entra-hybrid-identity/) / Q041 | Nothing | My lab choice is WIN-DC02, with its own approval, see [below](#what-must-never-go-on-win-fs01) | The sync stops, and I find out why. |
| [P13](../projects/project-13-enterprise-identity-integration/) / Q079 | Its shares are part of the final test | RADIUS (NPS) stays on the domain controller, where it already runs | I sign in to a switch with my domain account, then again when RADIUS is unavailable. |
| Q086 New department | One new folder, added to the access map | Accounts and groups are in the domain | A new department needs people, a folder and a policy by Friday. |

## House Rules

1. **Read the map first.** [server-map.json](server-map.json) lists what each project owns on the server. A new project may not reuse a name, port or folder that is taken.
2. **Add, never replace.** Names start with the project number, such as `P09 Weekly report`. A project may undo only its own parts.
3. **Department folders are only for departments.** They block scripts and programs and have a size limit. Tools go in `C:\Projects\Pnn`. Logs and reports go on their own disk, so a full log cannot stop the shares.
4. **Access changes go through [access-map.json](../projects/project-06-file-server-access-governance/scripts/access-map.json).** The Project 06 script removes any share access that is not in that file.
5. **The server stays in its place in the domain.** It is not moved to a test OU, because it would lose its policies. A new policy is limited to WIN-FS01 by name.
6. **One backup schedule per computer.** Windows Server Backup keeps only one. A project adds to it and never makes a second one, which would replace the first.
7. **A checkpoint is for the same evening only.** Going back to an old one would erase the work of every project since, and new files. It is deleted when the change is checked. Domain controllers are never rolled back this way.
8. **Restarts are planned.** Several projects share the remote management service (WinRM), so P09, P10 and Q039 are checked together after any change to it.
9. **Risky work goes to the throwaway copy first.** It is Q032-TEST, made from the same disk as WIN-FS01. It is reused and refreshed, so it does not become another server.
10. **After Project 07 starts, "leave the domain" is no longer an undo step.** Too much depends on the server by then.

## Ports

| Port | Used for | Owner |
|---:|---|---|
| 445 | Shared folders | P06 |
| 3389 | Remote Desktop for administrators | P06 |
| 5985 | Remote management and event collection | P09 and P10 |
| 6516 | Windows Admin Center | P09 |
| 80, 443 | Kept free | Nobody |

## What Must Never Go On WIN-FS01

Anything that can control the whole domain. If somebody broke into the file server, they must not reach every account from there.

- **Entra Connect.** Microsoft says to protect it as strictly [as a domain controller](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-install-prerequisites).
- **NPS/RADIUS** and its shared secrets.
- **Domain administrator sign-ins.** `adm-leonel` is not used on WIN-FS01, and not inside Windows Admin Center.
- **Ordinary people signing in to a desktop on it.** They use its folders over the network.

## Before More Is Added

| Need | Now | Wanted | When |
|---|---|---|---|
| Memory | 4 GB | 8 GB | Before P09 |
| Processors | 2 | 4 | Before P09 |
| Disk for logs and reports | None | One new 100 GB virtual disk | Before P09 |
| Windows licence | 180-day evaluation, ends June 26, 2027 | A permanent licence | Before P09, and well before the evaluation ends |

The host had 25 GB of memory and 903 GB on drive D free on December 28, 2026, so there is room.

**The licence is the biggest risk to this plan.** An evaluation server [starts shutting itself down](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/jj574204(v=ws.11)) after it expires. Microsoft allows an evaluation to be [converted with a product key](https://learn.microsoft.com/en-us/windows-server/get-started/upgrade-conversion-options). My host runs an activated Datacenter edition, which can [activate its own virtual machines](https://learn.microsoft.com/en-us/windows-server/get-started/automatic-vm-activation). Whether that works for this evaluation copy is not tested, so it is tried on Q032-TEST first.

## The Check That Protects Earlier Projects

[Test-SharedServer.ps1](Test-SharedServer.ps1) reads the server map and checks each finished project: its services, ports, shares, who may open them, blocked file types, limits, tasks and free space. It only reads.

Run it on WIN-FS01 **before and after** every change:

```powershell
.\Test-SharedServer.ps1
```

If something passed before and fails after, stop and undo the new change. After the server has been off, the shadow copy line fails until the next copy at 7 AM or noon. When a project is finished, change its entry in the map from `planned` to `active`, so every later project has to keep it working.

The check was tried on December 28, 2026 on a Windows 11 PC with made-up passing and failing entries. I ran it on WIN-FS01 for the first time that evening: [15 passed and 3 failed](../projects/project-06-file-server-access-governance/evidence/first-server-check.txt). The three were the licence, port 445 and the daily copy, before the server had a network card. On December 29, after the updates, [all 18 passed](../projects/project-06-file-server-access-governance/evidence/second-server-check.txt).

**One weak point remains.** WIN-FS01 and WIN-DC02 both run on the same physical computer, which is also the main domain controller. If that computer dies, all three are gone. Project 11 therefore needs backups on another machine.

## When A New Windows Server Is Allowed

Only when all three are true:

1. The project's goal cannot be reached with WIN-FS01, the domain controllers, WIN-WS01 or the throwaway copy.
2. The reason is written on the project page.
3. I have said yes.

No project from P06 to P13, and none of Q038, Q039, Q040, Q086 or Q088, needs one today. The one case that could change this is a real Remote Desktop service for everyday users, because those people should not work on the file server. I have no such need now.

## What Changed In The Old Plans

| Old plan | New plan | Why |
|---|---|---|
| Two new servers for Remote Desktop, WIN-RDS01 and WIN-RDWEB01 | None | The roles are installed on the domain controller, but no Remote Desktop deployment exists there. This was read from the server on December 28, 2026. |
| Windows Admin Center on the domain controller | On WIN-FS01 | Microsoft [does not support it](https://learn.microsoft.com/en-us/windows-server/manage/windows-admin-center/plan/installation-options) on a domain controller. A copy is already running there and has to be moved. |
| Security events collected on the domain controller | On WIN-FS01 | The logs survive if the domain controller is the machine in trouble. |
| A domain controller restore tested on the working WIN-DC02 | On an isolated copy | A practice restore must not put the real domain at risk. |
| The whole RADIUS service or domain taken offline for a test | One test device is pointed at an address that does not answer | Same lesson, without an outage. |
| WIN-WS01 with a 60 GB disk | 64 GB or more, with a virtual TPM and Secure Boot | Windows 11 needs it. |
