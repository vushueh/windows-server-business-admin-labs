# Authors the Q031 staged GPOs, unlinked. Run on the PDC as a domain administrator.
# Idempotent per GPO name. Never touches the two default GPOs. Linking is a separate step.
param(
    # Every SID that already holds each deny-logon right on the target, from the captured
    # baseline. Required so nothing is dropped; pass @() when the baseline shows no holder.
    [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$ExistingDenyInteractive,
    [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$ExistingDenyRemote
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Import-Module ActiveDirectory, GroupPolicy
$null = [Reflection.Assembly]::LoadWithPartialName('Microsoft.GroupPolicy.Management.Interop')
$null = [Reflection.Assembly]::LoadWithPartialName('Microsoft.GroupPolicy.Management')

$domain = 'Chongong.local'
$pdc = 'WIN-PRQD8TJG04M.Chongong.local'
$domainDn = 'DC=Chongong,DC=local'

function Get-OrNewGpo([string]$Name) {
    $g = Get-GPO -Name $Name -Server $pdc -ErrorAction SilentlyContinue
    if (-not $g) { $g = New-GPO -Name $Name -Server $pdc -Comment 'Q031 P05 staged baseline' }
    if ((Get-GPOReport -Guid $g.Id -ReportType Xml -Server $pdc) -match '<LinksTo>') { throw "$Name is already linked; refusing to rewrite a live policy." }
    $g
}

# Writes one native extension file and registers its client-side extension.
function Save-Extension($Gpo, [string]$Relative, [string]$Text, [Text.Encoding]$Encoding, [string]$Cse, [string]$Editor) {
    $native = New-Object Microsoft.GroupPolicy.GroupPolicyObject
    try {
        $native.OpenDSGpo("LDAP://$pdc/CN={$($Gpo.Id)},CN=Policies,CN=System,$domainDn", $false, $false)
        $root = $native.GetFileSystemPath([Microsoft.GroupPolicy.GpoSection]::Computer)
        $file = Join-Path $root $Relative
        New-Item -ItemType Directory -Force (Split-Path $file) | Out-Null
        [IO.File]::WriteAllText($file, $Text, $Encoding)
        $native.Save($true, $true, [guid]$Cse, [guid]$Editor)
    }
    finally { $native.Dispose() }
}

function Set-Reg($Gpo, [string]$Key, [string]$Name, [string]$Type, $Value) {
    $null = Set-GPRegistryValue -Guid $Gpo.Id -Server $pdc -Key $Key -ValueName $Name -Type $Type -Value $Value
}

function Set-Audit($Gpo, [object[]]$Rows) {
    $lines = @('Machine Name,Policy Target,Subcategory,Subcategory GUID,Inclusion Setting,Exclusion Setting,Setting Value')
    $word = @{ 1 = 'Success'; 2 = 'Failure'; 3 = 'Success and Failure' }
    foreach ($r in $Rows) { $lines += ",System,Audit $($r[0]),{$($r[1])},$($word[$r[2]]),,$($r[2])" }
    Save-Extension $Gpo 'Microsoft\Windows NT\Audit\audit.csv' (($lines -join "`r`n") + "`r`n") (New-Object Text.UTF8Encoding($false)) 'f3ccc681-b74c-4060-9f26-cd84525dca2a' '0F3F3735-573D-9804-99E4-AB2A69BA5FD4'
    Set-Reg $Gpo 'HKLM\SYSTEM\CurrentControlSet\Control\Lsa' 'SCENoApplyLegacyAuditPolicy' 'DWord' 1
}

function Set-Firewall($Gpo) {
    Set-NetFirewallProfile -PolicyStore "$domain\$($Gpo.DisplayName)" -Profile Domain, Private, Public -Enabled True `
        -DefaultInboundAction Block -DefaultOutboundAction Allow -AllowLocalFirewallRules True `
        -LogBlocked True -LogMaxSizeKilobytes 16384 -LogFileName '%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log'
}

$g = @{}
foreach ($n in 'P05-SRV-Audit', 'P05-SRV-Firewall', 'P05-WS-Audit', 'P05-WS-Firewall',
    'P05-WS-SessionSecurity', 'P05-WS-LocalAdministrators', 'P05-WS-Tier0LogonDeny') { $g[$n] = Get-OrNewGpo $n }

# An applied advanced audit policy sets every subcategory it does not list to "No Auditing".
# Both policies therefore carry the full Windows default set plus the Q031 additions.
$audit = @(
    @('Security State Change', '0CCE9210-69AE-11D9-BED3-505054503030', 1),
    @('System Integrity', '0CCE9212-69AE-11D9-BED3-505054503030', 3),
    @('Other System Events', '0CCE9214-69AE-11D9-BED3-505054503030', 3),
    @('Logon', '0CCE9215-69AE-11D9-BED3-505054503030', 3),
    @('Logoff', '0CCE9216-69AE-11D9-BED3-505054503030', 1),
    @('Account Lockout', '0CCE9217-69AE-11D9-BED3-505054503030', 3),
    @('Special Logon', '0CCE921B-69AE-11D9-BED3-505054503030', 1),
    @('Network Policy Server', '0CCE9243-69AE-11D9-BED3-505054503030', 3),
    @('Process Creation', '0CCE922B-69AE-11D9-BED3-505054503030', 1),
    @('Audit Policy Change', '0CCE922F-69AE-11D9-BED3-505054503030', 3),
    @('Authentication Policy Change', '0CCE9230-69AE-11D9-BED3-505054503030', 1),
    @('User Account Management', '0CCE9235-69AE-11D9-BED3-505054503030', 3),
    @('Computer Account Management', '0CCE9236-69AE-11D9-BED3-505054503030', 1),
    @('Security Group Management', '0CCE9237-69AE-11D9-BED3-505054503030', 3),
    @('Directory Service Access', '0CCE923B-69AE-11D9-BED3-505054503030', 1),
    @('Credential Validation', '0CCE923F-69AE-11D9-BED3-505054503030', 1),
    @('Kerberos Service Ticket Operations', '0CCE9240-69AE-11D9-BED3-505054503030', 1),
    @('Kerberos Authentication Service', '0CCE9242-69AE-11D9-BED3-505054503030', 1))
Set-Audit $g['P05-SRV-Audit'] $audit
Set-Audit $g['P05-WS-Audit'] $audit

Set-Firewall $g['P05-SRV-Firewall']
Set-Firewall $g['P05-WS-Firewall']

$sys = 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System'
$s = $g['P05-WS-SessionSecurity']
Set-Reg $s $sys 'InactivityTimeoutSecs' 'DWord' 600
Set-Reg $s $sys 'legalnoticecaption' 'String' 'Chongong.local - Authorized Use Only'
Set-Reg $s $sys 'legalnoticetext' 'String' 'This computer is part of the Chongong.local lab domain and is for authorized users only. Disconnect now if you are not an authorized user. Activity on this system may be reviewed by the administrator for operational and security purposes.'

# Local Administrators: Update, add one group, remove nothing.
$wsSid = (Get-ADGroup GG-WorkstationAdmins).SID.Value
$xml = @"
<?xml version="1.0" encoding="utf-8"?>
<Groups clsid="{3125E937-EB16-4b4c-9934-544FC6D24D26}"><Group clsid="{6D4A79E4-529C-4481-ABD0-F5BD7EA93BA7}" name="Administrators (built-in)" image="2" changed="2026-12-23 00:00:00" uid="{$([guid]::NewGuid().ToString().ToUpper())}"><Properties action="U" newName="" description="" deleteAllUsers="0" deleteAllGroups="0" removeAccounts="0" groupSid="S-1-5-32-544" groupName="Administrators (built-in)"><Members><Member name="CHONGONG\GG-WorkstationAdmins" action="ADD" sid="$wsSid"/></Members></Properties></Group></Groups>
"@
Save-Extension $g['P05-WS-LocalAdministrators'] 'Preferences\Groups\Groups.xml' $xml (New-Object Text.UTF8Encoding($false)) '17D89FEC-5C44-4972-B12D-241CAEF74509' '79F92669-4224-476C-9C5C-6EFB4D87DF4A'

$tier0 = (Get-ADGroup GG-Tier0-Admins).SID.Value
function ConvertTo-RightList([string[]]$Sids) {
    (@($Sids) + $tier0 | Where-Object { $_ } | ForEach-Object { $x = $_.TrimStart('*'); if ($x -like 'S-1-*') { "*$((New-Object Security.Principal.SecurityIdentifier($x)).Value)" } else { $x } } | Select-Object -Unique) -join ','
}
$deny = ConvertTo-RightList $ExistingDenyInteractive
$denyR = ConvertTo-RightList $ExistingDenyRemote
$inf = "[Unicode]`r`nUnicode=yes`r`n[Version]`r`nsignature=`"`$CHICAGO`$`"`r`nRevision=1`r`n[Privilege Rights]`r`nSeDenyInteractiveLogonRight = $deny`r`nSeDenyRemoteInteractiveLogonRight = $denyR`r`n"
Save-Extension $g['P05-WS-Tier0LogonDeny'] 'Microsoft\Windows NT\SecEdit\GptTmpl.inf' $inf ([Text.Encoding]::Unicode) '827D319E-6EAC-11D2-A4EA-00C04F79F83A' '803E14A0-B4FB-11D0-A0D0-00A0C90F574B'

foreach ($n in ($g.Keys | Sort-Object)) {
    $now = Get-GPO -Guid $g[$n].Id -Server $pdc
    [xml]$r = Get-GPOReport -Guid $now.Id -ReportType Xml -Server $pdc
    "$n id=$($now.Id) computerDS=$($now.Computer.DSVersion) sysvol=$($now.Computer.SysvolVersion) links=$($r.GetElementsByTagName('LinksTo').Count) ext=$(@($r.GPO.Computer.ExtensionData.Name) -join '|')"
}
