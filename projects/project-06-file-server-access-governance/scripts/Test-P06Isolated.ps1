<#
Runs ONLY on the disconnected throwaway copy (computer name Q032-TEST).
Makes local groups with the planned names and local people with random passwords that live only in memory,
then tries the shares as each person. Writes results.csv.
#>
param([string]$Out='C:\Q032\out')
$ErrorActionPreference='Stop'
if($env:COMPUTERNAME -ne 'Q032-TEST' -or (Get-CimInstance Win32_ComputerSystem).PartOfDomain){ throw 'Only for the isolated Q032-TEST computer.' }
# Windows cannot open even its own shares without a network card, so this test has one card on an empty private switch.
# 192.0.2.10 is a documentation address that is never used on real networks.
$nic=@(Get-NetAdapter | ? Status -eq 'Up'); if($nic.Count -ne 1){ throw 'Expected one card on the empty private switch.' }
if(!(Get-NetIPAddress -IPAddress 192.0.2.10 -ea SilentlyContinue)){ New-NetIPAddress -InterfaceIndex $nic[0].ifIndex -IPAddress 192.0.2.10 -PrefixLength 24 | Out-Null; Start-Sleep 5 }
if((Get-NetIPAddress -AddressFamily IPv4 | ? { $_.IPAddress -notmatch '^(127\.|169\.254\.|192\.0\.2\.10$)' }) -or (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ea SilentlyContinue)){ throw 'This is a real network. Stopping.' }
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Runtime.InteropServices; using System.Security.Principal; using System.Security.AccessControl; using System.Linq;
public static class P06 {
 [DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Unicode)] static extern bool LogonUser(string u,string d,string p,int t,int pr,out IntPtr h);
 [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
 [DllImport("kernel32.dll",SetLastError=true,CharSet=CharSet.Unicode)] static extern Microsoft.Win32.SafeHandles.SafeFileHandle CreateFile(string n,uint a,uint s,IntPtr p,uint c,uint f,IntPtr t);
 [DllImport("ntdll.dll")] static extern int NtFsControlFile(Microsoft.Win32.SafeHandles.SafeFileHandle h,IntPtr e,IntPtr a,IntPtr c,IntPtr[] io,uint code,IntPtr i,int il,byte[] o,int ol);
 // Asks the share for its old versions, the same list the Previous Versions tab uses.
 static string Snaps(string path){ using(var f=CreateFile(path,0x80000000,7,IntPtr.Zero,3,0x02000000,IntPtr.Zero)){
  if(f.IsInvalid) return "OPEN-ERROR "+Marshal.GetLastWin32Error();
  var b=new byte[65536]; int r=NtFsControlFile(f,IntPtr.Zero,IntPtr.Zero,IntPtr.Zero,new IntPtr[2],0x00144064,IntPtr.Zero,0,b,b.Length);
  if(r!=0) return "LIST-ERROR 0x"+r.ToString("X8");
  return "OK "+System.Text.Encoding.Unicode.GetString(b,12,Math.Min(b.Length-12,(int)BitConverter.ToUInt32(b,8))).Trim('\0').Replace('\0',','); } }
 public static string Do(string user,string pw,string op,string path,string arg){
  IntPtr h; if(!LogonUser(user,".",pw,2,0,out h)) return "LOGON-ERROR "+Marshal.GetLastWin32Error();
  try { using(WindowsIdentity.Impersonate(h)) { try { switch(op){
    case "list": return "OK "+String.Join(",",Directory.GetFileSystemEntries(path).Select(Path.GetFileName).OrderBy(x=>x).ToArray());
    case "versions": return Snaps(path);
    case "read": return "OK "+File.ReadAllText(path);
    case "write": File.WriteAllText(path,arg); return "OK";
    case "delete": File.Delete(path); return "OK";
    case "copy": File.Copy(path,arg,true); return "OK";
    case "size": using(var f=new FileStream(path,FileMode.Create)) f.SetLength(long.Parse(arg)); return "OK";
    case "acl": var a=File.GetAccessControl(path,AccessControlSections.Access); a.AddAccessRule(new FileSystemAccessRule(new SecurityIdentifier("S-1-1-0"),FileSystemRights.Read,AccessControlType.Allow)); File.SetAccessControl(path,a); return "OK";
    default: return "BAD-OP"; } }
   catch(UnauthorizedAccessException){ return "DENIED"; } catch(IOException e){ return "IO 0x"+Marshal.GetHRForException(e).ToString("X8"); } } }
  finally { CloseHandle(h); } } }
'@ -ReferencedAssemblies System.Core
$map=Get-Content "$PSScriptRoot\access-map.json" -Raw | ConvertFrom-Json
$people=[ordered]@{ 'q032-finance'='DL-Finance-Share-RW';'q032-finread'='DL-Finance-Share-RO';'q032-hr'='DL-HR-Share-RW';'q032-ituser'='DL-IT-Share-RW';'q032-itadmin'='DL-IT-Share-Full';'q032-mgmt'='DL-Management-Share-RW';'q032-sales'='DL-Sales-Share-RW';'q032-nobody'=$null }
$pw=@{}; $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
foreach($g in ($map.shares.grants.group | ? {$_} | select -Unique)){ if(!(Get-LocalGroup $g -ea SilentlyContinue)){ New-LocalGroup $g | Out-Null } }
foreach($u in $people.Keys){ $b=New-Object byte[] 24; $rng.GetBytes($b); $pw[$u]='aA1!'+[Convert]::ToBase64String($b)
  $sec=ConvertTo-SecureString $pw[$u] -AsPlainText -Force
  if(Get-LocalUser $u -ea SilentlyContinue){ Set-LocalUser $u -Password $sec; Enable-LocalUser $u }else{ New-LocalUser $u -Password $sec | Out-Null }
  Add-LocalGroupMember Users $u -ea SilentlyContinue
  if($people[$u]){ Add-LocalGroupMember $people[$u] $u -ea SilentlyContinue } }
& "$PSScriptRoot\Set-P06FileServer.ps1" -Stage Full -GroupAuthority $env:COMPUTERNAME -Apply | Set-Content "$Out\apply.txt"
& "$PSScriptRoot\Set-P06FileServer.ps1" -Stage Full -GroupAuthority $env:COMPUTERNAME -Apply | Set-Content "$Out\apply-second-run.txt"
try{
$res=New-Object Collections.ArrayList
function T($area,$who,$what,$expect,$got){ $ok= if($expect -is [scriptblock]){ [bool](& $expect $got) }else{ "$got" -eq "$expect" }
  [void]$res.Add([pscustomobject]@{Area=$area;Person=$who;Test=$what;Expected=$(if($expect -is [scriptblock]){$expect.ToString().Trim()}else{$expect});Got="$got";Pass=$ok}); $res | Export-Csv "$Out\results.csv" -NoTypeInformation }
function As($u,$op,$path,$arg=''){ [P06]::Do($u,$pw[$u],$op,$path,$arg) }
foreach($s in $map.shares){ Set-Content "$($map.root)\$($s.name)\seed.txt" "seed $($s.name)" -NoNewline }
# 1. Every person against every share.
foreach($u in $people.Keys){ foreach($s in $map.shares){
  $g=$s.grants | ? { $_.sid -or ($people[$u] -and $_.group -eq $people[$u]) } | select -First 1
  $r= if($g){"OK seed $($s.name)"}else{'DENIED'}; $w= if($g -and $g.ntfs -ne 'ReadAndExecute'){'OK'}else{'DENIED'}
  $unc="\\localhost\$($s.name)"
  T 'Access' $u "read $($s.name)" $r (As $u 'read' "$unc\seed.txt")
  T 'Access' $u "write $($s.name)" $w (As $u 'write' "$unc\by-$u.txt" 'hello') } }
# 2. Limits of a department member.
$f='\\localhost\Finance'
T 'Limits' 'q032-finance' 'cannot change permissions on own file' 'DENIED' (As 'q032-finance' 'acl' "$f\by-q032-finance.txt")
T 'Limits' 'q032-itadmin' 'can change permissions in IT' 'OK' (As 'q032-itadmin' 'acl' '\\localhost\IT\by-q032-itadmin.txt')
T 'Limits' 'q032-finread' 'cannot delete' 'DENIED' (As 'q032-finread' 'delete' "$f\seed.txt")
$hid="$($map.root)\Finance\Admins only"; New-Item $hid -ItemType Directory -Force | Out-Null
& icacls $hid /inheritance:r /grant '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' | Out-Null
T 'Hidden folder' 'q032-finance' 'does not see a folder they cannot open' {param($g) $g -like 'OK*' -and $g -notlike '*Admins only*'} (As 'q032-finance' 'list' $f)
# 3. Blocked files and quota.
foreach($n in 'tool.exe','run.ps1','run.bat'){ T 'File screen' 'q032-finance' "saving $n is refused" 'DENIED' (As 'q032-finance' 'write' "$f\$n" 'x') }
T 'File screen' 'q032-finance' 'saving budget.xlsx works' 'OK' (As 'q032-finance' 'write' "$f\budget.xlsx" 'x')
T 'Quota' 'SYSTEM' 'the disk itself has far more than 11 GB free' 'True' ((Get-Volume D).SizeRemaining -gt 50GB)
$q=Get-FsrmQuota -Path "$($map.root)\Sales"
T 'Quota' 'SYSTEM' 'Sales limit is hard, on, and 10 GB' 'True' (!$q.SoftLimit -and !$q.Disabled -and $q.Size -eq 10GB)
T 'Quota' 'q032-sales' '11 GB file is refused as disk full' {param($g) $g -in 'IO 0x80070070','IO 0x8007050F'} (As 'q032-sales' 'size' '\\localhost\Sales\big.bin' "$(11GB)")
T 'Quota' 'q032-sales' 'small file still works' 'OK' (As 'q032-sales' 'write' '\\localhost\Sales\small.txt' 'x')
# 4. Audit, using a local setting that stands in for the later policy.
& auditpol /set /subcategory:'{0CCE921D-69AE-11D9-BED3-505054503030}' /success:enable /failure:enable | Out-Null
if($LASTEXITCODE){ throw 'Audit setting failed.' }
$t0=Get-Date; Start-Sleep 1
T 'Audit' 'q032-hr' 'delete own file' 'OK' (As 'q032-hr' 'delete' '\\localhost\HR\by-q032-hr.txt')
T 'Audit' 'q032-sales' 'blocked from HR' 'DENIED' (As 'q032-sales' 'read' '\\localhost\HR\seed.txt')
Start-Sleep 3
$ev=Get-WinEvent -FilterHashtable @{LogName='Security';Id=4663;StartTime=$t0} -ea SilentlyContinue | ? { $d=@{}; ([xml]$_.ToXml()).Event.EventData.Data | % { $d[$_.Name]=$_.'#text' }
  $d.SubjectUserSid -eq (Get-LocalUser 'q032-hr').SID.Value -and $d.ObjectName -eq "$($map.root)\HR\by-q032-hr.txt" -and ([int]$d.AccessMask -band 0x10000) }
T 'Audit' 'q032-hr' 'delete is recorded with name and file (event 4663)' {param($g) [int]$g -ge 1} @($ev).Count
if($ev){ ($ev | select -First 1).Message | Set-Content "$Out\audit-event.txt" }
# 5. Shadow copy: run the script the daily task runs (Windows holds tasks back until the first sign-in), then the person restores their own file.
$text="original $([guid]::NewGuid())"; As 'q032-finance' 'write' "$f\restore-me.txt" $text | Out-Null
$dv=(Get-CimInstance Win32_Volume -Filter "DriveLetter='D:'").DeviceID
$old=@(Get-CimInstance Win32_ShadowCopy | % ID)
$task=Get-ScheduledTask 'P06 Shadow copies'; $file="$env:ProgramData\P06\New-ShadowCopy.ps1"
T 'Shadow copy' 'SYSTEM' 'the daily task is on, twice a day, and points at this script' 'True' ($task.Settings.Enabled -and $task.Triggers.Count -eq 2 -and $task.Actions[0].Arguments -like "*-File $file")
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $file *>&1 | Set-Content "$Out\shadow.txt"; $c=$LASTEXITCODE
T 'Shadow copy' 'SYSTEM' 'the copy script reports success' 0 $c
$sc=@(Get-CimInstance Win32_ShadowCopy | ? { $_.VolumeName -eq $dv -and $_.ClientAccessible -and $_.ID -notin $old })
T 'Shadow copy' 'SYSTEM' 'the copy script makes one new copy' 1 $sc.Count
if($sc.Count -ne 1){ throw 'No new shadow copy.' }
T 'Shadow copy' 'q032-finance' 'delete the file' 'OK' (As 'q032-finance' 'delete' "$f\restore-me.txt")
$old2=cmd /c "type `"$($sc[0].DeviceObject)\Shares\Finance\restore-me.txt`"" 2>&1
T 'Shadow copy' 'SYSTEM' 'the deleted file is inside the copy' $text "$old2"
$list=As 'q032-finance' 'versions' $f; "share says: $list","snapshot made: $($sc[0].InstallDate.ToUniversalTime().ToString('o'))" | Set-Content "$Out\versions.txt"
 $gmt=@(($list -replace '^OK ','') -split ',' | sort)[-1]
# OPEN, not counted as a pass or a failure: a person restoring their own file through Previous Versions.
# While Windows still waits at its first-run screens the share lists no old versions at all, even for a copy made
# with vssadmin on another drive. Repeat this after the first sign-in (docs/steps-that-need-approval.md, step E).
"share lists: $list","person opens it: $(As 'q032-finance' 'read' "$f\$gmt\restore-me.txt")","first-run screens finished: $(!(Get-ItemProperty HKLM:\SYSTEM\Setup).OOBEInProgress)" | Set-Content "$Out\open-previous-versions.txt"
cmd /c "copy `"$($sc[0].DeviceObject)\Shares\Finance\restore-me.txt`" `"$($map.root)\Finance\restore-me.txt`"" | Out-Null
T 'Shadow copy' 'SYSTEM' 'an administrator restores the file from the copy' 0 $LASTEXITCODE
T 'Shadow copy' 'q032-finance' 'opens the restored file and the text is right' "OK $text" (As 'q032-finance' 'read' "$f\restore-me.txt")
# 6. Backup to a second disk, then restore to another folder.
$bk=Get-Volume | ? FileSystemLabel -eq 'Q032-BACKUP'
function Versions { @((& wbadmin get versions "-backupTarget:$($bk.DriveLetter):" | sls 'Version identifier: (.+)').Matches | ? {$_} | % { $_.Groups[1].Value.Trim() }) }
$vOld=Versions
$o=& wbadmin start backup "-backupTarget:$($bk.DriveLetter):" "-include:$($map.root)" -quiet 2>&1; $c=$LASTEXITCODE; $o | Set-Content "$Out\backup.txt"
T 'Backup' 'SYSTEM' 'backup finishes' 0 $c
$ver=@(Versions | ? { $_ -notin $vOld }); if($c -or $ver.Count -ne 1){ throw 'No single new backup.' }
$rt="D:\RestoreTest-$([guid]::NewGuid())"; New-Item $rt -ItemType Directory | Out-Null
$o=& wbadmin start recovery "-version:$ver" -itemType:File "-items:$($map.root)\Finance" -recursive "-backupTarget:$($bk.DriveLetter):" "-recoveryTarget:$rt" -quiet 2>&1; $c=$LASTEXITCODE; $o | Set-Content "$Out\restore.txt"
T 'Backup' 'SYSTEM' 'restore finishes' 0 $c
$x=gci $rt -Recurse -Filter restore-me.txt -ea SilentlyContinue | select -First 1
T 'Backup' 'SYSTEM' 'restored file matches' $text $(if($x){[IO.File]::ReadAllText($x.FullName)}else{'missing'})
# 7. Settings read back.
T 'Settings' 'SYSTEM' 'every share is encrypted and hides folders' 7 @(Get-SmbShare | ? { $_.Name -in $map.shares.name -and $_.EncryptData -and $_.FolderEnumerationMode -eq 'AccessBased' }).Count
T 'Settings' 'SYSTEM' 'SMB 1 is off' 'False' (Get-SmbServerConfiguration).EnableSMB1Protocol
Get-SmbShareAccess -Name $map.shares.name | select Name,AccountName,AccessRight | Export-Csv "$Out\share-access.csv" -NoTypeInformation
$map.shares | % { $n=$_.name; (Get-Acl "$($map.root)\$n").Access | select @{n='Folder';e={$n}},IdentityReference,FileSystemRights,IsInherited } | Export-Csv "$Out\folder-access.csv" -NoTypeInformation
"passed $(@($res | ? Pass).Count) of $($res.Count)" | Set-Content "$Out\summary.txt"
$failed=@($res | ? { !$_.Pass }); if(!$res.Count -or $failed.Count){ throw "$($failed.Count) of $($res.Count) tests failed" }
}finally{ # The people are only for this test.
  foreach($u in $people.Keys){ Disable-LocalUser $u -ea SilentlyContinue }; $pw.Clear() }
