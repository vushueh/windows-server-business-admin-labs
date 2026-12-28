<# Read only. Shows a table; -Out also saves a new CSV and never replaces one. Lists every person who reaches each share, and through which groups. Run where the AD tools are installed. #>
param([string]$Out)
$ErrorActionPreference='Stop'; Import-Module ActiveDirectory
$map=Get-Content "$PSScriptRoot\access-map.json" -Raw | ConvertFrom-Json
$rows=New-Object Collections.ArrayList
function Walk($share,$grant,$group,$path,$seen){
  foreach($m in Get-ADGroupMember $group){
    if($m.objectClass -eq 'group'){ if($seen -notcontains $m.SID.Value){ Walk $share $grant $m.SamAccountName "$path > $($m.SamAccountName)" ($seen+$m.SID.Value) }; continue }
    $note=if($path -notmatch ' > '){'Added directly. Should be in a GG- group.'}else{''}; $on=''
    if($m.objectClass -eq 'user'){ $on=(Get-ADUser $m.SID).Enabled; if(!$on){ $note=($note+' Account is disabled.').Trim() } }
    [void]$rows.Add([pscustomobject]@{Share=$share;Access=$grant;Who=$m.SamAccountName;Type=$m.objectClass;Enabled=$on;Through=$path;Check=$note}) } }
foreach($s in $map.shares){
  if(!$s.grants){ [void]$rows.Add([pscustomobject]@{Share=$s.name;Access='FullControl';Who='Administrators of WIN-FS01';Type='group';Enabled='';Through='built in';Check=''}) }
  foreach($g in $s.grants){
    if($g.sid){ [void]$rows.Add([pscustomobject]@{Share=$s.name;Access=$g.ntfs;Who='Everyone who signs in';Type='built in';Enabled='';Through=$g.sid;Check=''}); continue }
    $n=$rows.Count; Walk $s.name $g.ntfs $g.group $g.group @((Get-ADGroup $g.group).SID.Value)
    if($rows.Count -eq $n){ [void]$rows.Add([pscustomobject]@{Share=$s.name;Access=$g.ntfs;Who='(nobody)';Type='';Enabled='';Through=$g.group;Check='Group is empty.'}) } } }
if($Out){ $rows | Export-Csv -LiteralPath $Out -NoTypeInformation -Encoding UTF8 -NoClobber }; $rows | ft -AutoSize
