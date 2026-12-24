# DC01 unreachable from VLAN 40: diagnosis (December 23, 2026, lab-clock date)

**Status:** Fixed and verified on December 23, 2026, with Leonel's approval. See [Applied](#applied). The diagnosis checks before it were read-only.

## Cause

`WIN-PRQD8TJG04M` (192.168.20.11) has static routes that send several lab subnets to `192.168.20.254`. That device no longer routes to them, so the DC's replies are dropped. Repository records identify `.254` as the old Cisco R1-2900 VLAN 20 interface. Those subnets are now routed by Route10.

| Check | Result |
| --- | --- |
| DC01 next hop to 192.168.40.20 | `192.168.20.254` |
| `tracert` from DC01 to `.1` of VLANs 30, 40, 70, 100, 200, 250 | `192.168.20.254 reports: Destination net unreachable` for all six |
| Same subnets from the admin PC (192.168.10.25) | All answer through Route10 |
| DC01 inbound firewall rules for 53, 88, 389, 445 | Allow from any address |
| DC01 DNS listening address | 192.168.20.11 only |
| From VLAN 40 during Project 05 | 192.168.20.12 answered, 192.168.20.11 did not |

The same fault affects all six subnets, not only VLAN 40. It also applies to traffic DC01 starts toward them.

DC02's route table was not read: port 22 is closed to the admin PC and remoting from DC01 returned nothing.

## Fix

Point the six routes at Route10's VLAN 20 gateway, `192.168.20.1`. Run on DC01:

```powershell
foreach ($p in '192.168.30.0/24','192.168.40.0/24','192.168.70.0/24','192.168.100.0/24','192.168.200.0/24','192.168.250.0/24') {
    Remove-NetRoute -DestinationPrefix $p -NextHop 192.168.20.254 -Confirm:$false
    New-NetRoute -DestinationPrefix $p -NextHop 192.168.20.1 -InterfaceAlias 'vEthernet (External-VLAN-Trunk)' -RouteMetric 1
}
```

The persistent 192.168.100.0/24 entry is bound to a stale interface name (`iftype0_0`). Confirm it is gone with `Get-NetRoute -PolicyStore PersistentStore`.

Management from 192.168.10.x does not use these routes, so the SSH session stays up.

## Verify

1. `tracert -d 192.168.40.1` from DC01 goes through `192.168.20.1`.
2. From a VLAN 40 guest: `Resolve-DnsName Chongong.local -Server 192.168.20.11` and `Test-NetConnection 192.168.20.11 -Port 389`. Both test VMs are off, so this needs one started.

Route10 rules between VLANs 20 and 40 were not inspected. DC02 working from VLAN 40 suggests they allow it, but step 2 is the proof.

## Rollback

Run the same loop with the two next hops swapped.

## Applied

The six routes, active and persistent, now point to `192.168.20.1`. The stale `iftype0_0` entry is gone.

| Check after the change | Result |
| --- | --- |
| `tracert` from DC01 to `.1` of VLANs 30, 40, 70, 100, 200, 250 | All arrive through `192.168.20.1` |
| DC01 to 192.168.30.10 (Security Onion) | Answers |
| From `Q031-SRV-TEST` on VLAN 40: DC01 TCP 53, 88, 135, 389, 445, 3268 | All connect |
| From the same VM: DNS query to 192.168.20.11 | Answers |
| From the same VM: secure channel and computer policy refresh | Works; received `P05-SRV-Audit`, `P05-SRV-Firewall` and `P05-Domain-AccountPolicy` through the production links |
| Replication summary | No failures |

The test VM was then shut down, disconnected and returned to its 8 network rules; its auto-close task was removed.

## DNS follow-up (read-only, December 23, 2026)

This replaces an earlier note that listed `192.168.50.182` under the domain name. That was wrong: the query included child names. The address is `DESKTOP-QVM6OQN`'s own record, refreshed December 23.

| Finding | Detail |
| --- | --- |
| Domain-level records for DC01 are missing from `Chongong.local` | No A record for .11 at the domain name, `DomainDnsZones` or `ForestDnsZones`. `_ldap`, `_kerberos`, `_kpasswd` and `_gc` under `_tcp.Chongong.local` list only WIN-DC02 |
| DC location still works | `_msdcs.Chongong.local` (aging off) still has DC01's service records, dated 2025-07-07 |
| DC01 cannot maintain its records | Netlogon `RegisterDnsARecords=0`; address registration is off on every adapter; event 5782 "No DNS servers configured" recurs about every four hours |
| Stale global catalog addresses | `gc._msdcs` also returns 192.168.247.1 and 192.168.81.1, which DC01 no longer has |

Likely, not proved: DC01's dynamic records in the aging zone were scavenged because they were never refreshed.

Effect: with WIN-DC02 down, the domain name and those four service names would have no answer, although DC01 is running.

Fix, approved by Leonel: add **static** records for DC01 (the three A records and its domain-level SRV records), which scavenging does not remove; remove the two stale `gc` addresses. Leave the Netlogon and adapter settings as they are. Rollback: remove the added records and re-add the two addresses.

**Applied December 23, 2026.** Added static records for DC01: three A records (domain name, `DomainDnsZones`, `ForestDnsZones`) and 13 SRV records mirroring WIN-DC02's in `Chongong.local`. Removed the two dead `gc._msdcs` addresses. After replication, both DCs return .11 and .12 for those names and both DCs for the service names.

Both zones were exported first to `C:\Windows\System32\dns` on DC01: `q031fix-zone-20261223.bak` and `q031fix-msdcs-20261223.bak`.

The new records are static, so if DC01's address changes or it is demoted they must be updated or removed by hand.
