# Project 06: File Server, NTFS, and Access Governance

- **Status:** In Progress
- **Project / Queue ID:** WIN-P06 / Q032
- **Owner:** windows-server-business-admin-labs
- **Scope:** one new file server, WIN-FS01, on the Hyper-V host. It is also the shared server for later projects
- **Risk:** the build is isolated. Joining the domain, changing groups or policies, and copying real files each need my separate approval.

## Why This Matters

Files should not live on a domain controller. If somebody breaks into a shared folder there, they are on the machine that controls every account. I want a separate file server where each department opens only its own folder, and where I can prove who has access.

## Portfolio Summary

**Situation:** My main domain controller also has the file server role. There is no department folder structure, no record of file changes, and no access review.

**Task:** Build a separate file server, give access through groups only, and test the design before it touches the real domain.

**Action:** I had the server built by script, with no connection to a real network. The same script was tried on a throwaway copy by eight test people against seven shares.

**Result:** WIN-FS01 exists with its folders, limits and daily copies in place, and I signed in to it for the first time on December 28, 2026. All 139 checks passed on the isolated copy that day. Since December 29, 2026 the server is updated and all 18 server checks pass. Still open: a person restoring their own file. Nothing in the real domain has changed.

## How To Read This Project

| Reader | Start here |
|---|---|
| Hiring manager | [Portfolio Summary](#portfolio-summary) and [What I Proved](#what-i-proved) |
| Technical reviewer | [Phase Status](#phase-status) and [Technical Evidence](#technical-evidence) |
| Future operator | [Steps that need approval](docs/steps-that-need-approval.md) |

## My Test Boundary

WIN-FS01 was built and first checked without a network card. Since the evening of December 28, 2026 it can reach the internet for updates, while [a block on its network card](evidence/network-block.txt) keeps it away from my home networks and the domain. The router is the only exception, because the internet does not work without it. The throwaway copy, Q032-TEST, has one card on an empty private switch, because Windows cannot open even its own shares without a card.

No password is stored in any script. Test people got random passwords that lived only in memory, and their accounts were turned off after each run. I left the Microsoft licence screen and the administrator password for the console.

## How This Project Runs

**Where it runs:** WIN-FS01. This project creates it, and later projects build on it. No new Windows Server is needed; see [One Shared Windows Server](../../shared-server/README.md).

### Part 1: Claude Prepares

- The server, its folders, limits and daily copies. Done and tested on the throwaway copy.
- A script for each remaining step, which only shows a plan until I add `-Apply`.

### Part 2: I Practise, With Claude Guiding

- I sign in for the first time and choose the administrator password. Done December 28, 2026.
- I follow the [approval guide](docs/steps-that-need-approval.md) from B to G: network and updates, groups, domain, department access, change recording and copying files.
- I save the [first result of the server check](evidence/first-server-check.txt). Done December 28, 2026.

**My practical case:** A Finance person deleted a file and wants it back today. At the same time, HR asks for a list of everybody who can open their folder. I solve both, then find out in the log who deleted the file.

Every step that changes a live system still waits for my yes. Before and after the work, the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects) shows that earlier projects still work.

## Who Can Open What

| Share | Can change files | Can only read |
|---|---|---|
| Finance | DL-Finance-Share-RW | DL-Finance-Share-RO (new, not created yet) |
| HR | DL-HR-Share-RW | |
| IT | DL-IT-Share-RW; DL-IT-Share-Full also controls permissions | |
| Management | DL-Management-Share-RW | |
| Sales | DL-Sales-Share-RW | |
| Shared | Administrators | Everyone who signs in |
| Archives | Administrators | |

The scripts read this table from one file, [access-map.json](scripts/access-map.json).

## Phase Status

"Tested" means it worked on the isolated copy. It is not a claim about the real domain.

| Phase | Work | Status |
|---:|---|---|
| 1 | Create WIN-FS01 VM | Complete: built and first signed in on December 28, 2026 |
| 2 | Domain join | Planned, needs approval |
| 3 | Install file server role | Complete |
| 4 | Create department shares | Tested; waits for the domain groups |
| 5 | Apply NTFS permissions | Tested; waits for the domain groups |
| 6 | Shadow copies | In Progress: runs by itself; one check is left |
| 7 | File auditing | Tested with a local setting; the policy needs approval |
| 8 | Quotas and file screens | Complete on WIN-FS01; behavior tested on the copy |
| 9 | Access-based enumeration | Tested |
| 10 | Access review process | Script written, not run |
| 11 | Copy files from the domain controller | Planned, needs approval for each share |
| 12 | Document and publish | In Progress |

## Phase 1: Create WIN-FS01

I first checked whether a spare server could be reused. Two were switched off, but one holds the proof for Project 05 and the other waits for my decision about deleting it, so I chose a new machine. The [build script](scripts/New-P06Vm.ps1) unpacks Windows Server 2022 from an installer whose fingerprint matched my earlier record. It refuses to run if a name or folder already exists. That gave me a clean disk for both the test copy and the real server. WIN-FS01 then set up its own data disk and folders and switched itself off.

![WIN-FS01 waiting at the Microsoft licence screen](screenshots/phase1-01-win-fs01-licence-screen.png)

*WIN-FS01 on December 28, 2026, waiting for a person to read the licence and choose the password.*

![Hyper-V settings of WIN-FS01 and Q032-TEST](screenshots/phase1-02-machines-on-the-host.png)

*Read from the Hyper-V host on December 28, 2026, before the first sign-in: both machines are off, WIN-FS01 has no network card, and the test copy is on the private switch.*

That evening I accepted the licence, chose the password and found all seven folders. I then ran the server check for the first time: 15 checks passed and 3 failed. The licence needs the internet, and nothing listened on port 445 while there was no network card. The third failure was the daily copy, which is explained in Phase 6. The proof is in [two more screenshots](docs/first-sign-in.md).

## Phase 2: Domain Join

This step waits for me. The installer dates from March 2022, so the server must be updated before it joins. I put it on VLAN 20 behind a temporary block instead of on VLAN 40 as first planned, because VLAN 40 is my attack lab. My first test showed no internet: the block also stopped the router. One exception for the router fixed it, and both domain controllers stayed out of reach. The [approval guide](docs/steps-that-need-approval.md) has the order, the checks and the undo. Joining will also give Project 05 the real member server its last phase is waiting for.

## Phase 3: Install The File Server Role

The file server, quota and backup features were added to the disk before its first start. That avoided connecting it to anything. DFS Namespaces was in the original plan, but one server with seven shares does not need it, so I left it out.

![Roles installed on WIN-FS01](screenshots/phase3-01-installed-roles.png)

*The saved readback from WIN-FS01: its version, disks and installed features.*

## Phase 4: Create Department Shares

The [setup script](scripts/Set-P06FileServer.ps1) makes seven encrypted shares. The earlier guide gave share access only to Domain Admins, which would have locked every department out. The script now grants each department group at the share as well as on the folder. On the real server, the department folders stay administrators-only until the domain groups are available.

## Phase 5: Apply NTFS Permissions

Each folder drops inherited access and names only SYSTEM, administrators and its own groups. Eight test people then tried to read and write in all seven shares, and [all 112 answers](evidence/isolated-test-results.csv) matched the table. A Finance person could not change permissions, even on a file they had made. This test used local groups with the planned names, so putting people in GG groups and GG groups in DL groups still has to be checked in the domain.

![Access test results](screenshots/phase5-01-access-test-results.png)

*All 139 results by area, and what the HR test person could and could not do.*

## Phase 6: Shadow Copies

The server keeps a copy at 7 AM and noon for 30 days. In the test, the copy script worked and an administrator restored a deleted file from it. I could not prove that a person can restore their own file: the share listed no old versions, even for a copy made with Microsoft's own tool on another drive. Windows was still waiting at its first-run screens, which may be the reason, so the [open result](evidence/open-previous-versions.txt) is kept.

On WIN-FS01, Windows refused the task around the time of my first sign-in, for a reason I have not proven. When I started it by hand afterwards, [it made the first copy](evidence/first-shadow-copy.txt). The next day it [started by itself](evidence/daily-copy-by-itself.txt) in the morning and at noon. One check is left in the approval guide: a person restoring their own file.

![Shadow copy and backup tests](screenshots/phase6-01-shadow-copy-and-backup-tests.png)

*An administrator got the deleted file back from the copy and from the backup, with the same text.*

![Windows Server Backup restore output](screenshots/phase6-02-restore-output.png)

*The saved output of the restore: six files recovered, none failed.*

## Phase 7: File Auditing

The folders record attempts to change or delete files. In the test, a delete appeared as [event 4663](evidence/audit-event.txt) with the person and the file name. The real setting will come from a new policy limited to WIN-FS01. The [policy script](scripts/New-P06AuditPolicy.ps1) refuses to link it if any other computer could receive it.

![Delete event 4663](screenshots/phase7-01-delete-event.png)

*The saved event names the test person and the file they deleted.*

## Phase 8: Quotas And File Screens

Each folder has a hard 10 GB limit and refuses programs and scripts. An 11 GB file was refused as "disk full" while the disk had far more space free, and a small file still saved. A file screen looks only at the name, so it slows down mistakes and simple malware but does not stop a renamed file.

![Limits and file screens on WIN-FS01](screenshots/phase8-01-limits-on-win-fs01.png)

*Read back from WIN-FS01: the size limit in bytes and the active file screen on every folder.*

![Limit and file screen tests](screenshots/phase8-02-limit-tests.png)

*The same limits tried on the test copy, with the hidden-folder test from Phase 9.*

## Phase 9: Access-Based Enumeration

This hides folders inside a share from people who cannot open them, and the test confirmed it. The original plan said it hides the shares themselves. It does not: a person can still see the name HR, but is refused when they open it.

## Phase 10: Access Review

The [review script](scripts/Get-P06AccessReview.ps1) lists every person, the share they reach and the groups that gave it to them. It flags disabled accounts and anyone added directly instead of through a GG group. It only reads, and it has not been run against the domain yet.

## Phase 11: Copy Files From The Domain Controller

The [copy script](scripts/Copy-P06Share.ps1) never overwrites or deletes, and it compares every file afterwards. I tried it on throwaway folders, where it kept an existing file and reported the clash. Real folders wait until I have seen what is shared today and approved each one.

## Phase 12: Document And Publish

This page, the scripts and the test results are published as the work happens. The project closes only when the steps that need approval are done or formally deferred.

## What I Proved

- Seven shares gave the right answer to eight people: 112 of 112 checks.
- People were refused where they should be: other departments, blocked file types and oversized files.
- A deleted file came back from a shadow copy and from a backup, with the same text.
- Running the setup twice gave the same plan both times.
- On WIN-FS01 itself, the daily copy runs without anybody starting it.
- WIN-FS01 can reach the internet while both domain controllers stay out of its reach.

## What Is Not Proved Yet

- Anything in the real domain, including the group nesting.
- A person restoring their own file.
- Access from another computer. The test people used the server itself.

## Technical Evidence

- [All test results](evidence/isolated-test-results.csv), [share access](evidence/share-access.csv) and [folder access](evidence/folder-access.csv)
- [Backup](evidence/backup.txt) and [restore](evidence/restore.txt) output
- [Test script](scripts/Test-P06Isolated.ps1)
- WIN-FS01 on its first evening: [server check](evidence/first-server-check.txt), [first copy](evidence/first-shadow-copy.txt), [network block](evidence/network-block.txt), [updates and activation](evidence/updates-and-activation.txt) and [second server check](evidence/second-server-check.txt)
- WIN-FS01 as built: [settings read back](evidence/win-fs01-readback.txt) and [what the script did](evidence/win-fs01-apply.txt)

## Reproduce Or Re-Verify

1. Read the header of each file in [scripts](scripts/). Never run the guest scripts on a domain controller; they refuse, but do not rely on it.
2. On a Hyper-V host, run `New-P06Vm.ps1` with `-Step Base`, then `-Step Seal`, then `-Step Vm -Name Q032-TEST`.
3. The test copy runs its checks and shuts down. The results are on its disk in `C:\Q032\out`.
4. To clean up, delete only the Q032-TEST machine, its folder and the `Q032-Private` switch.

## What Happens Next

The first sign-in is done. On December 29, 2026 the server was [up to date and activated](evidence/updates-and-activation.txt) until June 26, 2027, and [all 18 server checks passed](evidence/second-server-check.txt). Next I add the groups. The rest follows in the [approval guide](docs/steps-that-need-approval.md), one step at a time.
