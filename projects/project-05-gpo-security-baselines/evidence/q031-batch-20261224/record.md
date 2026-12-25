# Deferred-item test batch: December 24, 2026

I ran some of the deferred tests after closeout, on the two test computers only. **Nothing new is linked in production.** Two test-only policies were linked to the `P05-Staging` OUs for the run and unlinked afterwards.

| Policy | What it does |
| --- | --- |
| `P05-Test-AuditAll` | Success and failure auditing for every subcategory |
| `P05-Test-AdminCleanup` | Removes one named account from local Administrators |

## Results

| Phase | Test | Result |
| --- | --- | --- |
| 4 | Full audit set on client and server | Every subcategory each system lists is on: 60 on the client, 59 on the server ([client](ws-2-applied.txt), [server](srv-2-applied.txt)) |
| 5 | Client blocks an inbound connection | From DC01: port 4444 (no rule) blocked, port 4445 (temporary allow rule) open, in all three boots |
| 6 | Remove an unauthorized administrator | A disabled domain account was planted ([before](ws-1-before-and-plant.txt)) and removed by policy ([after](ws-2-applied.txt)) |
| 8 | Rollback with a full "before" record | Client and server compared equal after unlinking ([client](ws-3-rollback.txt), [server](srv-3-rollback.txt)) |
| 8 | Untouched control | The server did not change while the client was tested ([before](srv-0-control-before.txt), [after](srv-1-control-after.txt)) |
| 10 | Second DC | All 16 policies' files identical and policy links matching ([output](dc02-check.txt)) |

Compared settings: audit subcategories, local administrators, deny sign-in rights, lock and notice values, firewall profiles and removable-storage policy.

## Found

- The client firewall blocked the probe but **wrote no drop log**: `pfirewall.log` did not exist, although the profile reports blocked-packet logging on. Not diagnosed.
- The server recorded 31 security events in one idle minute with everything audited, against 3 to 27 without. One short sample is not a measure of log volume.

## Still not proven

- The rollback covers this batch's changes, not the whole first-day baseline, and was on Windows 10, not Windows 11.
- Admin removal covers a named account, not a sweep of unknown members.
- Full auditing is not linked in production.
- Remote Desktop source restriction, the screen lock engaging, a refused administrator sign-in, a real USB device and receipt on a real computer.

Cleanup: both test computers off, the client back in Workstations, test policies unlinked, the harness disabled and empty ([state](final-state.txt)). Policy exports are in [gpo-reports](gpo-reports/).

## Firewall log cause (same day)

The client has no `C:\Windows\System32\LogFiles\Firewall` folder; the server does. The firewall service runs with a restricted token and the parent folder grants it nothing, so it cannot create the folder and has nowhere to write. Both computers receive the same logging settings.

On the test client only, I created the folder and granted `NT SERVICE\mpssvc` full control. After the next restart `pfirewall.log` existed and held the blocked probes to port 4444. I then removed the folder, returning the client to its earlier state ([output](firewall-log-diagnosis.txt)).

**Not fixed in production.** Production workstations receive the logging setting; whether each has the folder has not been checked.

## Firewall log fix

`P05-WS-FirewallLogFolder` runs [a startup script](../../scripts/Set-FirewallLogFolder.ps1) that creates the folder and grants the firewall service access. It was linked only to the `P05-Staging` OU ([output](firewall-log-fix-test.txt), [export](gpo-reports/P05-WS-FirewallLogFolder.xml)).

| Step | Result |
| --- | --- |
| First restart | Folder created with the service permission; no log yet |
| Second restart | `pfirewall.log` recorded the blocked probe |
| Unlinked, folder removed, restarted | Folder stayed absent |

For production: the log starts one restart after the script first runs. Windows Fast Startup can skip startup scripts on "Shut down", so use Restart; this was not tested on a real PC. Unlinking the policy does not delete the folder.

### Linked in production

After the staged test I approved linking `P05-WS-FirewallLogFolder` to the Workstations OU (order 7). The test client received it through that link: folder created on the first restart, blocked probe logged on the second ([output](firewall-log-fix-production.txt)). The test client now keeps the folder. No real production computer has been checked. To roll back, unlink the policy.

After linking, DC02 showed the same policy files and links as DC01 for this policy, with no container differences (13 links).
