# Project 08 — Hyper-V Operations

**Status:** ⬜ Full P08 planned (requires Projects 06 and 07 complete); ✅ Q011 platform proof and Q012 platform execution complete in the Linux portfolio
**Skill:** `/winserver-p08` — written when this project starts

## Early Master-Queue Execution Proof

[Q011 — Isolated RHEL 10.2 Baseline on Hyper-V](q011-isolated-rhel-baseline/)
is the frozen public mirror of an earlier, separately gated master-queue
project executed here because this repository owns the selected Hyper-V host.
The canonical project record moved to
[`enterprise-linux-administration-labs`](https://github.com/vushueh/enterprise-linux-administration-labs/tree/main/projects/q011-isolated-rhel-baseline)
on 2026-07-22; that repository remains private until publication review
passes. Q011 does not start or complete the broader P08 inventory,
switch redesign, RDS migration, checkpoint-policy, or backup scope.

Q011 has passed its disconnected Minimal Install, service/security baseline,
corrected OPNsense DHCP reservation, NetworkManager autoconnect persistence,
Windows 11 SSH path, interactive Red Hat registration, BaseOS/AppStream
repository checks, and final Off/disconnected proof. Its Phase 7 patch window
stopped fail-closed when DNF requested three unapproved GPG-key imports; all
were declined, no package transaction or reboot occurred, and
`Phase7RecoveryPass=True`. Phase 7G then proved an intact package-owned key
file, valid digests for two repository-scoped cached RPM samples, and an empty
RPM trust list before returning `Phase7GEndStatePass=True`. Phase 7K then
imported exactly the three packaged Red Hat certificates, authenticated both
retained samples, invoked no DNF command, and returned
`Phase7KEndStatePass=True`. Phase 7P then completed one supported DNF history
transaction, booted the newest installed kernel, passed the final update and
control checks, and returned `Phase7PEndStatePass=True`. Phase 8 then proved
the stable controls, intended registration/trust/network/kernel/history
changes, and evidence-linked rebuild record before returning
`Phase8EndStatePass=True`. Phase 9 then selected the read-only retention
branch and confirmed the exact VM remained Off, disconnected, Untagged VLAN
0, DVD-empty, and checkpoint-free with `Phase9RetentionPass=True`. Q011 is
complete; the broader P08 scope remains planned.

[Q012 — RHEL systemd Break-Fix Lab](https://github.com/vushueh/enterprise-linux-administration-labs/tree/main/projects/q012-systemd-breakfix-lab)
is Q011's immediate queue successor and is owned by the private-staging Linux
portfolio. It completed on 2026-07-22 using a hash-verified offline copy of
Q011's VHDX, a disconnected clone with unique identities, and one disposable
custom service. The deterministic `203/EXEC` diagnosis, exact repair across
reboot, independent clean-checkpoint restore, checkpoint merge, and final
isolation all passed. This repository owns only the Hyper-V platform boundary.
Q011 is Off on `vSwitch-LAN`/Access VLAN 70 with zero checkpoints; Q012 is Off,
disconnected, Untagged/VLAN 0, GSI-disabled, DVD-free, checkpoint-free, and
merged to one base VHDX. SSH remains enabled inside Q012 by Leonel's decision
but is unreachable in that retained state.

The Q011 read-only discovery on 2026-07-19 found 20 host-level VM identity rows,
superseding the older 13-VM planning estimate for Q011 capacity/collision
purposes only. P08 still requires its own approved full inventory when it
starts.

## Objective

Audit and properly configure the Hyper-V infrastructure on WIN-PRQD8TJG04M.
Design virtual switch architecture with VLAN awareness, enforce checkpoint policy,
plan how the unused RDS roles leave the DC, and establish a VM backup strategy.

**Why eighth:** Projects 06 and 07 create WIN-FS01 and WIN-WS01. By Project 08, all VMs on the
host need a proper inventory. The RDS roles on the DC are the highest-risk item from P01,
and removing them needs a tested way back.

## Portfolio Summary

**Situation:** Hyper-V hosts 13 undocumented VMs with no inventory, no formal virtual switch
design, automatic checkpoints running on production VMs, and the RDS roles on the DC — the
highest-risk security finding from P01.

**Task:** Inventory and organize all VMs, design proper virtual switch architecture, enforce
checkpoint policy, prepare the removal of the RDS roles from the DC, and establish a tested
VM backup process.

**Action:** _(completed when project runs)_

**Result:** _(completed when project runs)_

## How This Project Runs

**Where it runs:** the Hyper-V host. Risky practice runs on Q032-TEST, the throwaway copy. No new Windows Server is needed; see [One Shared Windows Server](../../shared-server/README.md).

### Part 1: Claude Prepares

- Read the list of virtual machines, switches and checkpoints. Nothing is changed.
- Refresh the throwaway copy and check that it has no way into my network.
- Write the removal plan for the old Remote Desktop roles and try it on the copy.

### Part 2: I Practise, With Claude Guiding

- I check the inventory against Hyper-V Manager and fill in what each machine is for.
- I make a checkpoint, break the copy, and roll it back.
- I export the copy and start it again from the export.

**My practical case:** An update breaks a machine at five in the afternoon. I decide between a checkpoint, a backup and a repair, bring it back, and explain why a domain controller must never be rolled back this way.

Every step that changes a live system still waits for my yes. Before and after the work, the [server check](../../shared-server/README.md#the-check-that-protects-earlier-projects) shows that earlier projects still work.

## Environment Context

- Hyper-V host: WIN-PRQD8TJG04M (also the DC — this is the risk)
- Known VMs from AD: RADIUS01, GITEA (domain-joined); 11 others unknown
- RDS roles installed on the DC: Connection Broker, Gateway, Licensing, Session Host, Web Access
- Read on December 28, 2026: **no RDS deployment exists**, so there is no farm to move
- Target: remove the unused roles. No RDS server is built

## Virtual Switch Target Design

| Switch | Type | Purpose |
|--------|------|---------|
| vSwitch-External | External | Bridges to physical NIC — internet/LAN access for VMs |
| vSwitch-Internal | Internal | VM-to-VM + host communication — isolated lab segment |

## What Happens To The RDS Roles

| Component on the DC | Plan |
|---|---|
| Session Host, Connection Broker, Gateway, Web Access, Licensing | Remove after Phases 5 to 8, in Q040 |
| Administrator Remote Desktop | Stays. Windows allows two administrator sessions without these roles |
| NPS (RADIUS) | Stays on the DC. It must be checked before and after, because RD Gateway uses it |
| IIS | Leaves only if nothing else uses it |

If I ever need a real Remote Desktop service for everyday users, that is a separate decision. Those people should not work on the file server.

## Phases

| # | Phase | Key Action |
|---|-------|------------|
| 1 | Full VM Inventory | Document all 13 VMs: name, state, vCPU, RAM, disk, network, purpose |
| 2 | Virtual Switch Audit | Document current switch config, identify any broken VLAN assignments |
| 3 | Virtual Switch Redesign | Practise with a private switch on the throwaway copy. Write the target design. The working `vSwitch-LAN` stays, because WIN-DC02 and others depend on it |
| 4 | Checkpoint Policy | Try `ProductionOnly` on the throwaway copy, then apply it to a named list of VMs, never to all of them at once |
| 5 | Check That RDS Is Not Used | Read deployments, sessions, licences, IIS sites and scheduled jobs on the DC |
| 6 | Practise On The Copy | Install the same roles on the throwaway copy, use them, remove them, and write down what else disappears |
| 7 | Protect What Shares The Roles | Save the NPS and IIS settings outside this repository. RD Gateway and NPS are connected, and NPS serves my network devices |
| 8 | Write The Removal Plan | Order, checks, maintenance window and way back. This is also the preparation for Q040 |
| 9 | Remove RDS From DC | Belongs to Q040 and needs its own approval, a system state backup and a planned restart |
| 10 | VM Backup Strategy | Configure Windows Server Backup for all VMs; test restore one VM |
| 11 | Document + Push | VM inventory sheet, switch design diagram, STAR summary |

## Phase Detail

### Phase 1 — VM Inventory
```powershell
Get-VM | Select-Object Name, State, CPUUsage, MemoryAssigned, Uptime |
  Format-Table -AutoSize

# Full detail per VM
Get-VM | ForEach-Object {
  [PSCustomObject]@{
    Name        = $_.Name
    State       = $_.State
    vCPU        = $_.ProcessorCount
    RAM_GB      = [math]::Round($_.MemoryAssigned/1GB, 1)
    Disks_GB    = ($_ | Get-VMHardDiskDrive | Get-VHD | Measure-Object -Property Size -Sum).Sum / 1GB
    Network     = ($_ | Get-VMNetworkAdapter).SwitchName -join ","
  }
} | Format-Table -AutoSize
```

### Phase 4 — Checkpoint Policy
```powershell
# ProductionOnly: consistent checkpoints, and no silent fallback to the other kind.
# Name the machines. Do not include the domain controller WIN-DC02.
Set-VM -Name 'Q032-TEST' -CheckpointType ProductionOnly -AutomaticCheckpointsEnabled $false
```

### Phase 9 — Remove RDS from DC
```powershell
# Do not run while users are in active RDS sessions.
# Preconditions:
#   1. Phases 5 to 8 finished: nobody uses the roles, and the removal worked on the copy
#   2. No active sessions remain on WIN-PRQD8TJG04M, and NPS settings are saved
#   3. DC system state backup completed
#   4. Maintenance window approved because rebooting the DC affects AD/DNS/DHCP/NPS

$RdsFeatures = @(
  "Remote-Desktop-Services",
  "RDS-RD-Server",
  "RDS-Connection-Broker",
  "RDS-Gateway",
  "RDS-Licensing",
  "RDS-Web-Access"
)

Remove-WindowsFeature -Name $RdsFeatures -ComputerName WIN-PRQD8TJG04M -Restart:$false
# Reboot manually during the maintenance window after reviewing removal output.
```

## Verification Commands

```powershell
# Confirm RDS no longer on DC post-removal
Get-WindowsFeature Remote-Desktop-Services -ComputerName WIN-PRQD8TJG04M

# Confirm RADIUS still runs after the removal
Get-Service IAS -ComputerName WIN-PRQD8TJG04M

# Confirm switch assignments
Get-VMNetworkAdapter -VMName * | Select-Object VMName, SwitchName, IPAddresses

# Confirm checkpoint type
Get-VM | Select-Object Name, CheckpointType, AutomaticCheckpointsEnabled
```
