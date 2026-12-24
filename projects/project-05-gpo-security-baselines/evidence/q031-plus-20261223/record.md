# USB block and extra auditing: test run, December 23, 2026 (lab-clock date)

Three new policies close part of the [closeout audit](../q031-staged-20261223/closeout-audit.md) gaps. Each was linked only to a `P05-Staging` OU, tested, then unlinked. **None is linked in production.**

| Policy | Adds |
| --- | --- |
| `P05-WS-UsbBlock` | Denies read, write and execute on removable disks; denies read and write on portable devices such as phones |
| `P05-WS-AuditPlus` | The existing audit set plus Removable Storage and Sensitive Privilege Use |
| `P05-SRV-AuditPlus` | The same, plus File Share |

## Results

| Test | Result |
| --- | --- |
| Server applied | Three categories changed from No Auditing to Success and Failure; 1 share-access event and 11 privilege-use events recorded ([text](srv-1-applied.txt)) |
| Server rolled back | Audit settings identical to before ([before](srv-0-before.txt), [after](srv-2-rollback.txt)) |
| Client applied | All deny values present and both categories on ([text](ws-1-applied.txt)) |
| Client rolled back | Deny values gone, categories off, audit settings match the earlier production state ([text](ws-2-rollback.txt), [HTML](ws-3-gpresult-after-rollback.html)) |
| Cleanup | Test harness unlinked and disabled, test client moved back, both test computers off ([state](final-state.txt)) |

**Not tested:** no USB drive or phone was connected, so actual blocking is not proven. No removable-storage audit event was generated. Other removable media types (CD, floppy, tape) are not covered. Privilege use auditing can be noisy.

## Screenshots

USB block policy before linking:

<img src="../screenshots/p05-phase6-usb-block-policy.png" alt="P05-WS-UsbBlock settings report" width="900">

Server audit additions:

<img src="../screenshots/p05-phase4-server-audit-plus-policy.png" alt="P05-SRV-AuditPlus settings report" width="900">

Test client after rollback:

<img src="../screenshots/p05-phase10-client-gpresult-html.png" alt="HTML Group Policy result from the test client" width="900">
