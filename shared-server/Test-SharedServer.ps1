<#
Checks that every finished project on the shared server still works. Only reads; changes nothing.
Run it as administrator on WIN-FS01 before and after each change. The list is in server-map.json.
  -Csv <file> : also saves the results
Ends with exit code 0 when everything passed, 1 when something failed.
#>
[CmdletBinding()]
param([string]$Map,[string]$Csv,[string]$Domain='CHONGONG',[switch]$AnyComputer)
$ErrorActionPreference='Stop'
# Set here, because PowerShell 5.1 leaves $PSScriptRoot empty in the line above when started with -File.
if(!$Map){ $Map="$PSScriptRoot\server-map.json" }
$m=Get-Content $Map -Raw | ConvertFrom-Json
if(!$AnyComputer -and $env:COMPUTERNAME -ne $m.server){ throw "This is $env:COMPUTERNAME, but the map is for $($m.server)." }
function Get-Sid($n){ ([Security.Principal.NTAccount]$n).Translate([Security.Principal.SecurityIdentifier]).Value }
# Compares the real folder rights, share rights and blocked file types with the P06 access map.
# PreJoin checks only the folders that need no department group. Full checks all of them.
function Test-Access($c){
  $a=Get-Content $c.name -Raw | ConvertFrom-Json; $wrong=@(); $n=0
  $g=Get-FsrmFileGroup -Name 'P06 Blocked files' -ErrorAction Stop
  if(Compare-Object @($g.IncludePattern) @($a.blockedExtensions)){ $wrong+='the list of blocked file types' }
  foreach($s in $a.shares){
    if($c.stage -ne 'Full' -and ($s.grants | Where-Object { !$_.sid })){ continue }
    $n++; $p=Join-Path $a.root $s.name; $ntfs=@{'S-1-5-18'='FullControl';'S-1-5-32-544'='FullControl'}; $share=@{'S-1-5-32-544'='Full'}
    foreach($x in $s.grants){ $id=$(if($x.sid){$x.sid}else{Get-Sid "$Domain\$($x.group)"}); $ntfs[$id]=$x.ntfs; $share[$id]=$x.share }
    $acl=Get-Acl $p -ErrorAction Stop
    $have=@($acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier]) | ForEach-Object { "$($_.AccessControlType) $($_.IdentityReference.Value) $([int]$_.FileSystemRights) $([int]$_.InheritanceFlags)" })
    $want=@($ntfs.Keys | ForEach-Object { $r=New-Object Security.AccessControl.FileSystemAccessRule([Security.Principal.SecurityIdentifier]$_,$ntfs[$_],'ContainerInherit,ObjectInherit','None','Allow'); "Allow $_ $([int]$r.FileSystemRights) 3" })
    if(!$acl.AreAccessRulesProtected -or (Compare-Object $have $want)){ $wrong+="folder rights on $($s.name)" }
    $have=@(Get-SmbShareAccess -Name $s.name -ErrorAction Stop | ForEach-Object { "$($_.AccessControlType) $(Get-Sid $_.AccountName) $($_.AccessRight)" })
    if(!$have -or (Compare-Object $have @($share.Keys | ForEach-Object { "Allow $_ $($share[$_])" }))){ $wrong+="share rights on $($s.name)" }
    $f=Get-FsrmFileScreen -Path $p -ErrorAction Stop
    if(!$f.Active -or @($f.IncludeGroup) -notcontains 'P06 Blocked files'){ $wrong+="file blocking on $($s.name)" }
  }
  if(!$n){ throw 'The access map has no folders to check.' }
  return (!$wrong),$(if($wrong){"different: $($wrong -join ', ')"}else{"$n folders match the access map"})
}
function Test-One($c){
  switch($c.type){
    'service' { $s=Get-Service -Name $c.name -ErrorAction Stop; return ($s.Status -eq 'Running'),"$($s.Status)" }
    'port'    { $n=@(Get-NetTCPConnection -State Listen -LocalPort $c.name -ErrorAction SilentlyContinue).Count; return ($n -gt 0),$(if($n){'listening'}else{'nothing is listening'}) }
    'disk'    { $v=Get-Volume -DriveLetter $c.name -ErrorAction Stop; $p=[math]::Round(100*$v.SizeRemaining/$v.Size); return ($p -ge $c.minFreePercent),"$p% free" }
    'share'   { $s=Get-SmbShare -Name $c.name -ErrorAction Stop; return ($s.Path -eq $c.path -and $s.EncryptData),"$($s.Path), encrypted: $($s.EncryptData)" }
    'quota'   { $q=Get-FsrmQuota -Path $c.name -ErrorAction Stop; return ($q.Size -eq $c.sizeGB*1GB -and !$q.SoftLimit -and !$q.Disabled),"$($q.Size/1GB) GB, hard limit: $(!$q.SoftLimit)" }
    'access'  { return Test-Access $c }
    'task'    { $t=Get-ScheduledTask -TaskName $c.name -ErrorAction Stop; $i=$t | Get-ScheduledTaskInfo -ErrorAction Stop; $r=$i.LastTaskResult
                if($r -eq 267011){ return $false,'has not run yet' }
                $h=[math]::Round(((Get-Date)-$i.LastRunTime).TotalHours,1); $on=@($t.Triggers | Where-Object Enabled).Count
                # 267009 = is running now
                return ($t.State -ne 'Disabled' -and $on -gt 0 -and $r -in 0,267009 -and $h -le $c.maxHours),"$($t.State), result $r, ran $h hours ago, active triggers: $on" }
    'event'   { $e=Get-WinEvent -LogName $c.name -MaxEvents 1; $h=[math]::Round(((Get-Date)-$e.TimeCreated).TotalHours,1); return ($h -le $c.maxHours),"newest is $h hours old" }
    'backup'  { $b=(Get-WBSummary).LastSuccessfulBackupTime; if(!$b -or $b.Year -lt 2000){ return $false,'no good backup yet' }; $h=[math]::Round(((Get-Date)-$b).TotalHours,1); return ($h -le $c.maxHours),"$h hours old" }
    'licence' { $l=Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" | Select-Object -First 1
                if(!$l -or $l.LicenseStatus -ne 1){ return $false,'Windows is not activated' }
                if(!$l.GracePeriodRemaining){ return $true,'permanent' }; $d=[math]::Floor($l.GracePeriodRemaining/1440); return ($d -ge $c.minDays),"$d days left" }
    default   { throw "The map uses an unknown check: $($c.type)" }
  }
}
$out=foreach($p in $m.projects){ if($p.status -notin 'active','planned'){ throw "$($p.id) has an unknown status: $($p.status)" }
  if($p.status -eq 'planned'){ continue }
  foreach($c in $p.checks){ try{ $ok,$seen=Test-One $c }catch{ $ok=$false; $seen=$_.Exception.Message }
    [pscustomobject]@{ Project=$p.id; Check=$(if($c.type -eq 'access'){"access, $($c.stage)"}else{"$($c.type) $($c.name)".Trim()}); Result=$(if($ok){'pass'}else{'FAIL'}); Seen=$seen } } }
if(!$out){ throw 'The map has nothing to check.' }
$out | Format-Table -AutoSize -Wrap | Out-Host
if($Csv){ $out | Export-Csv $Csv -NoTypeInformation }
$bad=@($out | Where-Object Result -eq 'FAIL').Count
"$(@($out).Count-$bad) passed, $bad failed"
if($bad){ exit 1 } else { exit 0 }
