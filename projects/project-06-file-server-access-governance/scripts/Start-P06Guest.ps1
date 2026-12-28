# Runs once at first start inside the disconnected guest, as SYSTEM. Writes C:\Q032\out, then shuts down.
$ErrorActionPreference='Stop'
# Refuse every other computer before touching a disk or reaching the shutdown at the end.
$cs=Get-CimInstance Win32_ComputerSystem
if($cs.Name -notin 'WIN-FS01','Q032-TEST' -or $cs.PartOfDomain -or $cs.Model -ne 'Virtual Machine'){ throw 'Wrong computer.' }
$out='C:\Q032\out'; New-Item $out -ItemType Directory -Force | Out-Null
$ProgressPreference='SilentlyContinue'
if(Test-Path "$out\done.txt"){ exit }
try{
  Start-Transcript "$out\guest-log.txt" -Append | Out-Null
  if($cs.Name -ne 'Q032-TEST' -and (Get-NetAdapter -ea SilentlyContinue | ? Status -eq 'Up')){ throw 'A network is connected. Stopping.' }
  $test=$env:COMPUTERNAME -eq 'Q032-TEST'
  $raw=@(Get-Disk | ? { $_.PartitionStyle -eq 'RAW' } | sort Size -Descending); $wantGB=if($test){'200,40'}else{'200'}
  if($raw -and (($raw | % { [int]($_.Size/1GB) }) -join ',') -ne $wantGB){ throw 'Unexpected disks.' }
  foreach($d in $raw){
    $big=$d.Size -ge 100GB; if($d.IsOffline){ Set-Disk $d.Number -IsOffline $false }; Set-Disk $d.Number -IsReadOnly $false
    Initialize-Disk $d.Number -PartitionStyle GPT
    $l=if($big){'D'}else{'E'}; New-Partition -DiskNumber $d.Number -UseMaximumSize -DriveLetter $l | Format-Volume -FileSystem NTFS -NewFileSystemLabel $(if($big){'Data'}else{'Q032-BACKUP'}) -Confirm:$false | Out-Null }
  foreach($s in 'srmsvc','LanmanServer','VSS'){ $n=0; while($n -lt 30){ try{ if($s -ne 'VSS'){ Start-Service $s }; break }catch{ Start-Sleep 4; $n++ } } }
  if($test){ & C:\Q032\Test-P06Isolated.ps1 -Out $out }
  else{ & C:\Q032\Set-P06FileServer.ps1 -Stage PreJoin | Set-Content "$out\plan.txt"; & C:\Q032\Set-P06FileServer.ps1 -Stage PreJoin -Apply | Set-Content "$out\apply.txt"
    & { Get-ComputerInfo -Property CsName,WindowsProductName,OsVersion,OsBuildNumber; Get-Volume | ft DriveLetter,FileSystemLabel,Size,SizeRemaining; Get-WindowsFeature | ? Installed | ft Name; Get-SmbShare | ft Name,Path,EncryptData,FolderEnumerationMode; Get-FsrmQuota | ft Path,Size,SoftLimit; Get-FsrmFileScreen | ft Path,Active,IncludeGroup; Get-ScheduledTask 'P06 Shadow copies' | ft TaskName,State; gci D:\Shares | % { $_.FullName; (Get-Acl $_.FullName).Access | ft IdentityReference,FileSystemRights,IsInherited } } | Out-String -Width 160 | Set-Content "$out\readback.txt" }
  'OK' | Set-Content "$out\done.txt"
}catch{ "FAILED line $($_.InvocationInfo.ScriptLineNumber) $($_.InvocationInfo.ScriptName): $_" | Set-Content "$out\done.txt" }
finally{ try{Stop-Transcript | Out-Null}catch{}; & sc.exe delete P06First | Out-Null; & shutdown /s /t 5 }
