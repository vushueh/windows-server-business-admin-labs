# WIN-FS01: the first evening

On December 28, 2026 I signed in to WIN-FS01 for the first time. Claude guided me one step at a time, and I did the work at the console.

## The seven folders

After I accepted the licence and chose the password, all seven folders were there.

<img src="../screenshots/phase1-03-first-sign-in-seven-folders.png" alt="File Explorer on WIN-FS01 showing seven folders in D:\Shares" width="900">

## The first server check

I ran the check that protects every later project. It gave 15 passes and 3 failures.

<img src="../screenshots/phase1-04-first-server-check.png" alt="PowerShell on WIN-FS01 showing 15 checks passed and 3 failed" width="900">

| Failed line | Why | State |
|---|---|---|
| Licence | Windows needs the internet to activate | Activated until June 26, 2027 |
| Port 445 | Nothing listened while there was no network card | To be checked again after the updates |
| Shadow copies | Windows refused the task around the time of the first sign-in. The cause is not proven | I started it by hand and [it made a copy](../evidence/first-shadow-copy.txt) |

## The network

The server got a network card with a [temporary block](../evidence/network-block.txt). The first test failed, because the block also stopped the router. After one exception for the router, the internet worked and both domain controllers stayed out of reach.

## The updates

The first round took about two and a half hours and restarted the server twice. A new search then found the December update, KB5143584. It stayed at "Installing - 100%", so I went to bed and asked Claude to look after it.

Claude waited until the server had been quiet for 15 minutes, then asked for a normal restart at 12:31 AM on December 29. It took 12 minutes to begin, and the server restarted twice. By 1:22 AM it was calm again, with the same address and the block still in place. 
In the morning I signed in, and Windows said it was up to date. KB5143584 is on the installed list, and Windows is activated until **June 26, 2027**. The [full result](../evidence/updates-and-activation.txt) is saved.

<img src="../screenshots/phase2-01-updates-and-activation.png" alt="PowerShell on WIN-FS01 listing KB5143584 and the trial end date, June 26, 2027" width="900">

## Still open

- The daily copy starting by itself at 7 AM or noon.
- A second run of the server check.
