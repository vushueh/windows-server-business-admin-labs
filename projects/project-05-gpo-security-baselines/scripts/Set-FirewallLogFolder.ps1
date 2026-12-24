# Creates the Windows Firewall log folder and lets the firewall service write to it. Safe to run at every startup.
$d = "$env:SystemRoot\System32\LogFiles\Firewall"
if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
icacls $d /grant 'NT SERVICE\mpssvc:(OI)(F)' | Out-Null
