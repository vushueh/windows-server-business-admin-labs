# Execution Roadmap

This repo is the Windows identity and administration family, but I will not build
it in isolation. The Windows work creates the identity backbone, then each
milestone should connect to another family so the homelab grows like one operated
environment instead of several disconnected projects.

## Operating Rule

Work in project order inside this repo, but rotate across families after each
major Windows milestone.

- Build the Windows foundation.
- Verify it with a real client, log source, network device, SOC tool, or service.
- Document the evidence.
- Move to the next family checkpoint before continuing too far ahead.

## Starting Base

The first base is Projects 01 through 05. These must be good enough before the
rest of the Windows family can be trusted.

| Order | Windows project | What must be true before moving on | Cross-family check |
|-------|-----------------|------------------------------------|--------------------|
| 1 | P01 Server Baseline | Server role inventory, admin model, lockout policy, firewall/RDP posture, and break/fix evidence are documented. | Homelab-management status reflects the DC as a critical identity platform. |
| 2 | P02 AD Architecture | Managed OU structure, tiered admin/service accounts, AGDLP groups, delegated admin, and the `WIN-DC02` replica DC are documented. | NetOps/SOC docs know which AD groups will later control access. |
| 3 | P03 DNS Engineering | DC DNS, forwarders, reverse zones, stale-record handling, secondary DNS, and DNS break/fix tests are documented. | NetOps tools can resolve key Windows, firewall, Proxmox, and SOC hosts by name. |
| 4 | P04 DHCP/IPAM Integration | Windows DHCP role state, AD DNS client behavior, Hyper-V VM addressing, and Route10/OPNsense authority handoff are documented. | Route10 owns the full addressing plan; OPNsense/NetOps topology and Windows clients agree with it. |
| 5 | P05 GPO Baselines | Audit, firewall, lockout/password, workstation restrictions, and Tier 0 logon restrictions are staged and verified. | SOC/Wazuh has the audit events needed for Windows case studies. |

## One Shared Server

Later projects build on WIN-FS01 instead of asking for a new server each time. Claude prepares each project first, then I do the practical part with guidance. The rules, the project map and the check that protects earlier work are in [One Shared Windows Server](../shared-server/README.md).

## Rotation Plan

Use this as the working rhythm after the starting base.

| Rotation | Windows focus | Other family to touch | Why |
|----------|---------------|-----------------------|-----|
| A | P01-P02 identity foundation | Network Operations / SOC docs | Define who can administer what before wiring more tools into AD. |
| B | P03-P04 DNS and DHCP/IPAM integration | Route10 + OPNsense + NetOps monitoring | Routing, DHCP authority, DNS, and monitoring must agree on hostnames and subnets. |
| C | P05-P07 GPO, file access, client lifecycle | SOC / Wazuh | A domain client and audit policy create realistic Windows security events. |
| D | P08-P09 Hyper-V and PowerShell | Homelab automation / backup workflows | VM lifecycle, backup, and admin scripts become repeatable operations. |
| E | P10 security monitoring | SOC family | WEF, Wazuh, and incident playbooks become portfolio-ready SOC evidence. |
| F | P11 backup and DR | Homelab-management runbooks | Restore evidence proves the environment is operated, not just built. |
| G | P12 M365/Entra | ServiceNow planning | Users, groups, licenses, and mail/admin workflows feed tickets and service requests. |
| H | P13 identity integration | CML, CCNA, OPNsense, Proxmox, FreePBX, SOC | One AD identity should work across the lab with documented fallback paths. |

## Project Done Criteria

Each project is done only when these exist:

| Requirement | Evidence |
|-------------|----------|
| Plain-language summary | Project README explains what was built and why it matters. |
| Before state | Audit output, screenshots, or notes show the starting condition. |
| Build record | Commands, GUI steps, scripts, or config exports are saved without secrets. |
| Verification | Expected commands/screenshots prove the result works. |
| Rollback or recovery | A safe undo/recovery path is written. |
| Cross-family note | The README says which other family this project affects next. |
| Portfolio hook | A short STAR summary is updated with real results. |

## Immediate Work Queue

Start here:

1. Use the completed P02 AD structure as the identity base for NetOps/SOC alignment.
2. Use the completed Project 03 two-DC DNS work as the name-resolution base.
3. Project 04 DHCP/IPAM Integration is complete; use its handoff for Route10,
   OPNsense, NetOps, and monitoring inventory.
4. Run Project 05 GPO Security Baselines.
5. Build Project 07 `WIN-WS01` only after P05 and the required file/share pieces are ready.

This order gives the lab a stable identity, name-resolution, addressing
handoff, and policy base before the SOC, ServiceNow, FreePBX, and case-study
work depends on it.
