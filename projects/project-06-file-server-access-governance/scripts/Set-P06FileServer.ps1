<#
Builds the folders, permissions, quotas, file screens, shadow copies and shares from access-map.json.
Runs ON the file server, never on a domain controller.
  PreJoin : no department group is used. Department folders stay administrators-only and are not shared.
  Full    : every group in the map must resolve first, or nothing is changed.
Default is a plan. Add -Apply to change anything. Safe to run again.
#>
[CmdletBinding()]
param([ValidateSet('PreJoin','Full')][string]$Stage='PreJoin',
      [string]$GroupAuthority='CHONGONG',
      [string]$Map="$PSScriptRoot\access-map.json",
      [switch]$Apply)
$ErrorActionPreference='Stop'
if((Get-CimInstance Win32_ComputerSystem).DomainRole -ge 4){ throw 'This is a domain controller. Stopping.' }
$m=Get-Content $Map -Raw | ConvertFrom-Json
$vol=Get-Volume -DriveLetter $m.root[0]
if($vol.FileSystem -ne 'NTFS' -or $m.root[0] -eq $env:SystemDrive[0]){ throw 'The shares need their own NTFS data disk.' }
$adm=[Security.Principal.SecurityIdentifier]'S-1-5-32-544'; $sys=[Security.Principal.SecurityIdentifier]'S-1-5-18'; $every=[Security.Principal.SecurityIdentifier]'S-1-1-0'
function Resolve-Grant($g){ if($g.sid){ return [Security.Principal.SecurityIdentifier]$g.sid }
  ([Security.Principal.NTAccount]"$GroupAuthority\$($g.group)").Translate([Security.Principal.SecurityIdentifier]) }
# Resolve every group before the first change.
$ids=@{}; $missing=@()
foreach($s in $m.shares){ foreach($g in $s.grants){ if($g.sid -or $Stage -eq 'Full'){ $k="$($g.group)$($g.sid)"
  try{ $ids[$k]=Resolve-Grant $g }catch{ $missing+=$k } } } }
if($missing){ throw "Groups not found, nothing changed: $($missing -join ', ')" }
foreach($s in $m.shares){ $have=Get-SmbShare -Name $s.name -ea SilentlyContinue
  if($have -and $have.Path -ne (Join-Path $m.root $s.name)){ throw "A different share is already called $($s.name). Nothing changed." }
  if($have -and $Stage -eq 'PreJoin' -and ($s.grants | ? { !$_.sid })){ throw "$($s.name) is already shared. PreJoin would remove its groups. Nothing changed." } }
function Say($t){ "[{0}] {1}" -f $(if($Apply){'APPLY'}else{'PLAN'}),$t }
function New-Acl($grants){
  $a=New-Object Security.AccessControl.DirectorySecurity
  $a.SetAccessRuleProtection($true,$false); $a.SetOwner($adm)
  $r={param($id,$right) New-Object Security.AccessControl.FileSystemAccessRule($id,$right,'ContainerInherit,ObjectInherit','None','Allow')}
  $a.AddAccessRule((& $r $sys 'FullControl')); $a.AddAccessRule((& $r $adm 'FullControl'))
  foreach($g in $grants){ $a.AddAccessRule((& $r $ids["$($g.group)$($g.sid)"] $g.ntfs)) }
  $audit='CreateFiles,AppendData,Delete,DeleteSubdirectoriesAndFiles,ChangePermissions,TakeOwnership'
  $a.AddAuditRule((New-Object Security.AccessControl.FileSystemAuditRule($every,$audit,'ContainerInherit,ObjectInherit','None','Success,Failure')))
  $a }
Say "root $($m.root): administrators and SYSTEM only"
if($Apply){ New-Item $m.root -ItemType Directory -Force | Out-Null; Set-Acl $m.root (New-Acl @()) }
$fg='P06 Blocked files'
Say "file group '$fg': $($m.blockedExtensions -join ' ')"
if($Apply){ if(Get-FsrmFileGroup -Name $fg -ea SilentlyContinue){ Set-FsrmFileGroup -Name $fg -IncludePattern $m.blockedExtensions }else{ New-FsrmFileGroup -Name $fg -IncludePattern $m.blockedExtensions | Out-Null } }
foreach($s in $m.shares){
  $p=Join-Path $m.root $s.name
  $use=@($s.grants | Where-Object { $_.sid -or $Stage -eq 'Full' })
  $ready=($use.Count -eq @($s.grants).Count)
  Say "$p <- $(if($use){($use | % {"$($_.group)$($_.sid)=$($_.ntfs)"}) -join ', '}else{'administrators only'})"
  if($Apply){ New-Item $p -ItemType Directory -Force | Out-Null; Set-Acl $p (New-Acl $use)
    if(!(Get-FsrmQuota -Path $p -ea SilentlyContinue)){ New-FsrmQuota -Path $p -Size ($m.quotaGB*1GB) | Out-Null }
    Set-FsrmQuota -Path $p -Size ($m.quotaGB*1GB) -SoftLimit:$false -Disabled:$false
    if(!(Get-FsrmFileScreen -Path $p -ea SilentlyContinue)){ New-FsrmFileScreen -Path $p -Active -IncludeGroup $fg | Out-Null }
    Set-FsrmFileScreen -Path $p -Active:$true -IncludeGroup $fg }
  if(!$ready){ Say "share $($s.name): waits for the domain groups"; continue }
  Say "share $($s.name): encrypted, no offline copies, hides folders a person cannot open"
  if($Apply){
    $admName=$adm.Translate([Security.Principal.NTAccount]).Value
    if(!(Get-SmbShare -Name $s.name -ea SilentlyContinue)){ New-SmbShare -Name $s.name -Path $p -FullAccess $admName -EncryptData $true -CachingMode None -FolderEnumerationMode AccessBased | Out-Null }
    Set-SmbShare -Name $s.name -EncryptData $true -CachingMode None -FolderEnumerationMode AccessBased -Force
    $want=@{$admName='Full'}; foreach($g in $use){ $want[$ids["$($g.group)$($g.sid)"].Translate([Security.Principal.NTAccount]).Value]=$g.share }
    foreach($x in Get-SmbShareAccess -Name $s.name){ if(!$want.ContainsKey($x.AccountName)){ Revoke-SmbShareAccess -Name $s.name -AccountName $x.AccountName -Force | Out-Null } }
    foreach($k in $want.Keys){ Revoke-SmbShareAccess -Name $s.name -AccountName $k -Force -ea SilentlyContinue | Out-Null; Grant-SmbShareAccess -Name $s.name -AccountName $k -AccessRight $want[$k] -Force | Out-Null } }
}
Say 'SMB 1 off, signing required'
if($Apply){ Set-SmbServerConfiguration -EnableSMB1Protocol $false -RequireSecuritySignature $true -Force }
Say 'shadow copies 07:00 and 12:00 every day, removed after 30 days'
if($Apply){
  $drive="$($m.root[0]):"
  & vssadmin Resize ShadowStorage /For=$drive /On=$drive /MaxSize=40GB | Out-Null
  if($LASTEXITCODE){ & vssadmin Add ShadowStorage /For=$drive /On=$drive /MaxSize=40GB | Out-Null }
  if($LASTEXITCODE){ throw 'Could not reserve space for shadow copies.' }
  $dir="$env:ProgramData\P06"; New-Item $dir -ItemType Directory -Force | Out-Null
  $da=New-Object Security.AccessControl.DirectorySecurity; $da.SetAccessRuleProtection($true,$false); $da.SetOwner($adm)
  foreach($i in $sys,$adm){ $da.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule($i,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))) }
  Set-Acl $dir $da
  @"
`$ErrorActionPreference='Stop'
`$v=(Get-CimInstance Win32_Volume -Filter "DriveLetter='$drive'").DeviceID
`$r=Invoke-CimMethod -ClassName Win32_ShadowCopy -MethodName Create -Arguments @{Volume='$drive\';Context='ClientAccessible'}
if(!`$r -or `$r.ReturnValue -ne 0 -or !`$r.ShadowID){ exit 1 }
Get-CimInstance Win32_ShadowCopy | Where-Object { `$_.VolumeName -eq `$v -and `$_.ClientAccessible -and `$_.InstallDate -lt (Get-Date).AddDays(-30) } | Remove-CimInstance
"@ | Set-Content "$dir\New-ShadowCopy.ps1" -Encoding UTF8
  $act=New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File $dir\New-ShadowCopy.ps1"
  Register-ScheduledTask -TaskName 'P06 Shadow copies' -Action $act -Trigger (New-ScheduledTaskTrigger -Daily -At 7am),(New-ScheduledTaskTrigger -Daily -At 12pm) -User 'SYSTEM' -RunLevel Highest -Force | Out-Null
}
Say "finished stage $Stage"
